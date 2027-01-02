#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: returns where a flock of a kind could be around a point, for storm_core_placement_fnc_selectPlaces.
*
* Notes:
* - A flock that is only remembered comes first: while one of the kind has its home in the area, and no player is closer to it
*   than distanceMin, only those are returned, with their id. So a group of players gets the flock back that sat there before,
*   and a flock that is remembered never makes a group have too many.
* - Otherwise plants that no flock lives or sits in, see storm_fx_avifauna_fnc_findPlants.
* - Nothing in a zone without birds, see storm_fx_avifauna_fnc_isBlocked, and no flock that flies away for good.
*
* Arguments:
* 0: Center <ARRAY>
* 1: Radius in metres <NUMBER>
* 2: How many at most <NUMBER>
* 3: Request, "kind", "distanceMin" and "targets" (the units the flocks are placed around) are used <HASHMAP>
*
* Return Value:
* [plant, id of the flock that is remembered there] or [plant, [perch ASL, height]] for each <ARRAY>
*
* Example:
* [getPosATL player, 400, 3, _request] call storm_fx_avifauna_fnc_findPlaces
*
* Public: No
*/

params ["_position", "_radius", "_count", "_request"];

private _kind = _request get "kind";
private _distanceMin = _request getOrDefault ["distanceMin", 0];
private _targets = _request getOrDefault ["targets", []];

private _remembered = [];
private _taken = [];
{
    private _home = _y get "home";
    _taken pushBack _home;
    _taken pushBack (_y get "place");
    if (
        (_y get "kind") isEqualTo _kind
        && { !(_y get "isNear") }
        && { !(_y get "isFixed") }
        && { !(_y get "isRemoved") }
        && { _home isEqualType objNull }
        && { !isNull _home }
        && { damage _home < 1 }
        && { _home distance2D _position <= _radius }
        && { _targets findIf { _x distance2D _home < _distanceMin } < 0 }
        && { !([_y get "homePosition"] call FUNC(isBlocked)) }
    ) then {
        _remembered pushBack [_home, _x];
    };
} forEach GVAR(record);

if ( _remembered isNotEqualTo [] ) exitWith { _remembered select [0, _count] };

(_this call (GVAR(definition) get "findPlants")) select {
    !((_x select 0) in _taken) && { !([(_x select 1) select 0] call FUNC(isBlocked)) }
}
