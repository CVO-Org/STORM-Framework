#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: picks the trees that drop leaves, around groups of players. A tree stays for a random time, then another one
* takes over, which reads like single gusts.
*
* Notes:
* - Players within radius of each other are one group. The groups are formed the same way every time (by the hash of
*   the units, not by chance), and every tree belongs to the group whose leader is nearest. So two groups close to each
*   other never trim the trees of the other one.
* - A lone player gets half of maxTrees, a group of 4 or more all of them.
* - A tree is dropped when its time is up, when it is destroyed, when no player is within radius any more,
*   or when its group has more trees than the intensity allows.
* - New trees are never closer to a player than distanceMin.
*
* Arguments:
* 0: Units the trees are chosen around <ARRAY>
* 1: Values of the effect preset <HASHMAP>
* 2: Intensity, 0..1 <NUMBER>
* 3: Trees that drop leaves right now: [tree, kind, time when it stops] for each <ARRAY>
* 4: Finds trees around a place: [position, radius, how many] -> [[tree, kind], ...] <CODE> (default: storm_sfx_leaves_fnc_findTrees)
* 5: Time <NUMBER> (default: CBA_missionTime)
*
* Return Value:
* The new list of trees, in the same form as argument 3 <ARRAY>
*
* Example:
* [call storm_sfx_leaves_fnc_getTargets, _values, 1, []] call storm_sfx_leaves_fnc_selectTrees
*
* Public: No
*/

params ["_targets", "_values", "_intensity", "_active", ["_find", FUNC(findTrees)], ["_time", CBA_missionTime]];

private _radius      = _values get "radius";
private _distanceMin = _values get "distancemin";
private _maxTrees    = _values get "maxtrees";
private _lifeMin     = _values get "lifemin";
private _lifeMax     = (_values get "lifemax") max _lifeMin;

// what may stay
private _kept = _active select {
    _x params ["_tree", "", "_timeEnd"];
    !isNull _tree
    && { damage _tree < 1 }
    && { _time < _timeEnd }
    && { _targets findIf { _x distance2D _tree <= _radius } >= 0 }
};

// groups: the first remaining unit, everyone within radius of it, and so on
private _rest = [_targets, [], { hashValue _x }] call BIS_fnc_sortBy;
private _groups = [];
while { _rest isNotEqualTo [] } do {
    private _leader = _rest select 0;
    private _members = _rest select { _x distance2D _leader <= _radius };
    _rest = _rest - _members;
    _groups pushBack [_leader, count _members];
};
private _leaders = _groups apply { _x select 0 };

// the leader nearest to a place
private _fnc_owner = {
    params ["_object"];
    private _distances = _leaders apply { _x distance2D _object };
    _leaders select (_distances find selectMin _distances)
};

private _trees = [];
{
    _x params ["_leader", "_count"];

    private _budget = round (_intensity * _maxTrees * linearConversion [1, 4, _count, 0.5, 1, true]);
    private _own = _kept select { ([_x select 0] call _fnc_owner) isEqualTo _leader };

    // too many, the intensity went down: the ones that would stop soonest go first
    if ( count _own > _budget ) then {
        _own = [_own, [], { _x select 2 }, "DESCEND"] call BIS_fnc_sortBy;
        _own resize _budget;
    };
    _trees append _own;

    private _missing = _budget - count _own;
    if ( _missing <= 0 ) then { continue };

    // a few more than needed: some may be too close to a player, chosen already, or nearer to another group
    private _candidates = ([getPosATL _leader, _radius, _missing * 3] call _find) select {
        private _tree = _x select 0;
        _tree distance2D _leader <= _radius
        && { _kept findIf { (_x select 0) isEqualTo _tree } < 0 }
        && { _trees findIf { (_x select 0) isEqualTo _tree } < 0 }
        && { _targets findIf { _x distance2D _tree < _distanceMin } < 0 }
        && { ([_tree] call _fnc_owner) isEqualTo _leader }
    };

    for "_i" from 1 to (_missing min count _candidates) do {
        private _chosen = _candidates deleteAt floor random count _candidates;
        _chosen params ["_tree", "_kind"];
        _trees pushBack [_tree, _kind, _time + _lifeMin + random (_lifeMax - _lifeMin)];
    };
} forEach _groups;

_trees
