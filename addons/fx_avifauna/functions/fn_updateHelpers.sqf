#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: gives the flocks a helper object while there is a Zeus, and deletes those that are no longer needed. A flock of a
* module keeps the module as its helper. A flock whose helper a Zeus deleted goes at once, and for HELPER_BLOCK seconds the
* server puts no flock of its own into its plant.
*
* Notes:
* - A flock that a module or a script has set always has one, and a flock that the server places around the players has
*   one while a player is near its home, as every tree of the leaf fall has one. So a Zeus can take any flock away.
* - The helper is at the home of the flock, also while the flock is away, and it goes along when the flock gets another
*   home.
* - storm_fx_avifauna_helpers holds the helpers that the server made, id of the flock -> helper object.
* - storm_fx_avifauna_curators holds the Zeuses that have got the helpers already, so one that comes later gets them too,
*   and with them the modules that keep the flocks away from a place.
* - Nothing happens when a Zeus moves a helper.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_fx_avifauna_fnc_updateHelpers
*
* Public: No
*/

private _curators = allCurators;
private _helpers = GVAR(helpers);
private _flocks = values GVAR(record);

// a Zeus deleted the module or the helper: the flock goes, and its plant stays empty for a while
{
    private _id = _x get "id";
    if ( (_x get "helpers") findIf { isNull _x } >= 0 || { _id in _helpers && { isNull (_helpers get _id) } } ) then {
        // crows that circle fly to a plant, and nothing has to stay empty
        if ( "circle" in _x ) then {
            [_x] call FUNC(endCircle);
        } else {
            GVAR(zones) pushBack [_x get "homePosition", HELPER_RADIUS, CBA_missionTime + HELPER_BLOCK, []];
            [_x] call FUNC(deleteFlock);
        };
    };
} forEach _flocks;

// the modules and the objects of scripts, and id -> flock for those that need a helper of the server
private _own = [];
private _wanted = createHashMap;
{
    if ( _x get "isRemoved" || { _x getOrDefault ["isSettling", false] } || { !((_x get "id") in GVAR(record)) } ) then { continue };
    private _objects = _x get "helpers";
    if ( _objects isNotEqualTo [] ) then {
        _own append _objects;
        continue
    };
    if ( _curators isNotEqualTo [] && { _x get "isFixed" || { _x get "isNear" } } ) then { _wanted set [_x get "id", _x] };
} forEach _flocks;

// where the home of a flock is, for its helper: position ATL
private _fnc_place = {
    params ["_home"];
    if ( _home isEqualType objNull ) then { getPosATL _home } else { ASLToATL _home }
};

{
    if ( !isNull _y && { _x in _wanted } ) then {
        // the flock has another home now. Where a Zeus has moved the helper to doesn't matter until then
        private _home = (_wanted get _x) get "home";
        if ( _home isNotEqualTo (_y getVariable [QGVAR(home), _home]) ) then {
            _y setPosATL ([_home] call _fnc_place);
            _y setVariable [QGVAR(home), _home];
        };
        continue
    };
    _helpers deleteAt _x;
    // the server deletes it, not a Zeus
    _y removeAllEventHandlers "Deleted";
    deleteVehicle _y;
} forEach +_helpers;

// a Zeus that wasn't there before gets what already exists
private _newCurators = _curators - GVAR(curators);
if ( _newCurators isNotEqualTo [] ) then {
    private _existing = _own + values _helpers;
    { _existing append (_x select 3) } forEach GVAR(zones);
    _existing = _existing select { !isNull _x };
    { _x addCuratorEditableObjects [_existing, false] } forEach _newCurators;
};

private _created = [];
{
    if ( _x in _helpers ) then { continue };
    private _home = _y get "home";
    private _position = [_home] call _fnc_place;
    // a plain logic, not a module: nothing runs when it is created, and players without Zeus don't see it
    private _helper = (createGroup [sideLogic, true]) createUnit [QGVAR(Helper), _position, [], 0, "CAN_COLLIDE"];
    _helper setPosATL _position;
    _helper setVariable [QGVAR(home), _home];
    _helpers set [_x, _helper];
    _created pushBack _helper;
} forEach _wanted;
if ( _created isNotEqualTo [] ) then { [_created] call FUNC(shareHelper) };

GVAR(curators) = _curators;
