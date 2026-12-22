#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: picks the trees that drop leaves, around groups of players. A tree stays for a random time, then another one
* takes over, which reads like single gusts.
*
* Notes:
* - Players within radius of each other are one group and share their trees. A lone player gets half of maxTrees,
*   a group of 4 or more all of them.
* - A tree is dropped when its time is up, when it is destroyed, when no player is within radius any more,
*   or when there are more trees than the intensity allows.
* - New trees are never closer to a player than distanceMin.
*
* Arguments:
* 0: Units the trees are chosen around <ARRAY>
* 1: Values of the effect preset <HASHMAP>
* 2: Intensity, 0..1 <NUMBER>
* 3: Trees that drop leaves right now: [tree, kind, time when it stops] for each <ARRAY>
* 4: Finds the trees around a place, see storm_sfx_leaves_fnc_findTrees <CODE> (default: storm_sfx_leaves_fnc_findTrees)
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
private _trees = _active select {
    _x params ["_tree", "", "_timeEnd"];
    !isNull _tree
    && { damage _tree < 1 }
    && { _time < _timeEnd }
    && { _targets findIf { _x distance2D _tree <= _radius } >= 0 }
};

// groups of players: one random player, everyone within radius of them, and so on
private _rest = +_targets;
while { _rest isNotEqualTo [] } do {
    private _leader = selectRandom _rest;
    private _members = _rest select { _x distance2D _leader <= _radius };
    _rest = _rest - _members;

    private _budget = round (_intensity * _maxTrees * linearConversion [1, 4, count _members, 0.5, 1, true]);
    private _own = _trees select { (_x select 0) distance2D _leader <= _radius };

    // too many, the intensity went down: the ones that would stop soonest go first
    if ( count _own > _budget ) then {
        _own = [_own, [], { _x select 2 }, "ASCEND"] call BIS_fnc_sortBy;
        _trees = _trees - (_own select [0, count _own - _budget]);
        continue;
    };

    if ( count _own isEqualTo _budget ) then { continue };

    private _candidates = ([getPosATL _leader, _radius] call _find) select {
        private _tree = _x select 0;
        _tree distance2D _leader <= _radius
        && { _trees findIf { (_x select 0) isEqualTo _tree } < 0 }
        && { _targets findIf { _x distance2D _tree < _distanceMin } < 0 }
    };

    for "_i" from 1 to ((_budget - count _own) min count _candidates) do {
        private _chosen = _candidates deleteAt floor random count _candidates;
        _chosen params ["_tree", "_kind"];
        _trees pushBack [_tree, _kind, _time + _lifeMin + random (_lifeMax - _lifeMin)];
    };
};

_trees
