#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: decides which places stay and picks new ones, around groups of players. A place stays for a random time, then another
* one takes over.
*
* Notes:
* - Players within groupRadius of each other are one group, see storm_core_placement_fnc_groupTargets. Every place belongs to the
*   group whose leader is nearest. So two groups close to each other never trim the places of the other one.
* - A lone player gets loneShare of count, a group of 4 or more all of them.
* - A place is dropped when its time is up, when it isn't valid any more, when no player is near any more,
*   or when its group has more places than count allows.
* - With stepMax a group gets new places one after the other, and when it has too many, they go the same way. It doesn't hold back
*   places that are dropped for another reason.
* - With groupRadius the areas of two groups can overlap. So a group only gets a new place while fewer than its number are within
*   radius of its leader, no matter whose they are. Otherwise a player between many groups would have the places of all of them.
*   This only holds back new places: which ones a group loses still depends on its own alone.
* - New places are never closer to a player than distanceMin.
* - With leadTime the places are picked and kept around the point where a player will be after this time. So someone who moves has them
*   ahead and not behind. Who shares places and distanceMin still go by where the players are now.
*
* Keys of the request:
* - count: places for a group of 4 or more, the intensity is already in it <NUMBER>
* - loneShare: share of count for a lone player <NUMBER> (default: 1)
* - stepMax: how many places a group gets, or loses because it has too many, in one run at most <NUMBER> (default: no limit)
* - radius: metres around a player in which places are picked <NUMBER>
* - groupRadius: metres within which players share their places, for groups smaller than radius. With it, the places of other groups
*   within radius of the leader count too before a new one is picked <NUMBER> (default: radius, only the places of the group count)
* - areas: where places are picked, [offset from a player, radius] for each <ARRAY> (default: one area around the player with radius)
* - distanceMin: metres to the next player <NUMBER>
* - lifeMin, lifeMax: seconds a place stays <NUMBER>
* - margin: a place that is active may be this many times further away than a new one <NUMBER> (default: 1)
* - leadTime: seconds that the places are ahead of a player who moves, on foot or in a vehicle <NUMBER> (default: 0)
* - Any other key is for findPlaces, which gets the request too.
*
* Arguments:
* 0: Units the places are picked around <ARRAY>
* 1: Request <HASHMAP>
* 2: Places that are active right now: [place, data, time when it ends] for each <ARRAY>
* 3: Definition of the type, findPlaces and isValid are used, see storm_core_placement_fnc_register <HASHMAP>
* 4: Time <NUMBER>
*
* Return Value:
* The new list of places, in the same form as argument 2 <ARRAY>
*
* Example:
* [_targets, _request, [], _definition, CBA_missionTime] call storm_core_placement_fnc_selectPlaces
*
* Public: No
*/

params ["_targets", "_request", "_active", "_definition", "_time"];

private _count       = _request get "count";
private _loneShare   = _request getOrDefault ["loneShare", 1];
private _stepMax     = _request getOrDefault ["stepMax", 1e10];
private _radius      = _request get "radius";
private _groupRadius = _request getOrDefault ["groupRadius", _radius];
private _areas       = _request getOrDefault ["areas", [[[0, 0, 0], _radius]]];
private _distanceMin = _request get "distanceMin";
private _lifeMin     = _request get "lifeMin";
private _lifeMax     = (_request get "lifeMax") max _lifeMin;
private _margin      = _request getOrDefault ["margin", 1];
private _leadTime    = _request getOrDefault ["leadTime", 0];

private _findPlaces = _definition get "findPlaces";
private _isValid    = _definition get "isValid";

// where a unit will be after leadTime, ATL. It stays at the same height, because places are on the ground
private _fnc_getAhead = {
    params ["_unit"];
    (velocity vehicle _unit) params ["_speedX", "_speedY"];
    (getPosATL _unit) vectorAdd [_speedX * _leadTime, _speedY * _leadTime, 0]
};

private _fnc_isNear = {
    params ["_place", "_position", ["_factor", 1]];
    _areas findIf {
        _x params ["_offset", "_areaRadius"];
        (_position vectorAdd _offset) distance2D _place <= _areaRadius * _factor
    } >= 0
};

// what may stay
private _positions = _targets apply { [_x] call _fnc_getAhead };
private _kept = _active select {
    _x params ["_place", "_data", "_timeEnd"];
    _time < _timeEnd
    && { [_place, _data] call _isValid }
    && { _positions findIf { [_place, _x, _margin] call _fnc_isNear } >= 0 }
};

private _groups = [_targets, _groupRadius] call FUNC(groupTargets);
private _centers = _groups apply { [_x select 0] call _fnc_getAhead };

// number of the group whose leader is nearest to a place
private _fnc_owner = {
    params ["_place"];
    private _distances = _centers apply { _x distance2D _place };
    _distances find selectMin _distances
};

// [number of the group, how many places it may have, its places] for each group. All groups first, so each of them knows what the others keep
private _shares = [];
{
    _x params ["", "_members"];
    private _group = _forEachIndex;

    private _budget = round (_count * linearConversion [1, 4, count _members, _loneShare, 1, true]);
    private _own = _kept select { ([_x select 0] call _fnc_owner) isEqualTo _group };

    // too many, the intensity went down: the ones that would end soonest go first
    if ( count _own > _budget ) then {
        _own = [_own, [], { _x select 2 }, "DESCEND"] call BIS_fnc_sortBy;
        _own resize (_budget max (count _own - _stepMax));
    };
    _shares pushBack [_group, _budget, _own];
} forEach _groups;

// the places of all groups
private _all = [];
{ _all append (_x select 2) } forEach _shares;

{
    _x params ["_group", "_budget", "_own"];
    private _center = _centers select _group;

    // limited here and not at the end, so the search costs no more than what it is for
    private _missing = (_budget - count _own) min _stepMax;
    if ( "groupRadius" in _request ) then {
        _missing = _missing min (_budget - ({ (_x select 0) distance2D _center <= _radius } count _all));
    };
    if ( _missing <= 0 ) then { continue };

    // a few more than needed: some may be too close to a player, picked already, or nearer to another group
    private _found = [];
    {
        _x params ["_offset", "_areaRadius"];
        // areas can overlap
        { _found pushBackUnique _x } forEach ([_center vectorAdd _offset, _areaRadius, _missing * 3, _request] call _findPlaces);
    } forEach _areas;
    private _candidates = _found select {
        private _place = _x select 0;
        [_place, _center] call _fnc_isNear
        && { _kept findIf { (_x select 0) isEqualTo _place } < 0 }
        && { _all findIf { (_x select 0) isEqualTo _place } < 0 }
        && { _targets findIf { _x distance2D _place < _distanceMin } < 0 }
        && { ([_place] call _fnc_owner) isEqualTo _group }
    };

    for "_i" from 1 to (_missing min count _candidates) do {
        private _chosen = _candidates deleteAt floor random count _candidates;
        _chosen params ["_place", "_data"];
        private _new = [_place, _data, _time + _lifeMin + random (_lifeMax - _lifeMin)];
        _own pushBack _new;
        _all pushBack _new;
    };
} forEach _shares;

// group by group, so the order only changes with the places
private _places = [];
{ _places append (_x select 2) } forEach _shares;
_places
