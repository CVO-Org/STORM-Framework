#include "..\script_component.hpp"

/*
* Author: Zorn
* Server, every "tick" seconds of CfgStorm_Avifauna >> Fallen while the birds are on: crows circle over a place with several
* dead, see storm_fx_avifauna_fnc_addCircle. Setting "Crows over the fallen".
*
* Notes:
* - By day. The dead lie within "radius" metres of one of them, each has been dead for "quietTime" seconds, and the places
*   around them have heard nothing for as long, see storm_fx_avifauna_fnc_getFright.
* - A player is within the radius of the flocks, the place is in no zone without birds, and no storm is on that birds flee
*   from (storm_fx_avifauna_storms).
* - Every body counts once, and every place has its crows once: storm_fx_avifauna_fallen holds the places.
* - One circle per run, and never more than "circlesMax" at once.
* - The dead in a vehicle don't count, nothing can be seen of them.
*
* Arguments:
* 0: Sun or moon, 0 night, 1 day <NUMBER> (default: now)
*
* Return Value:
* Crows were sent <BOOL>
*
* Example:
* [] call storm_fx_avifauna_fnc_updateFallen
*
* Public: No
*/

params [ ["_sun", sunOrMoon] ];

private _time = CBA_missionTime;

// since when the server knows each of them as dead
private _dead = allDeadMen select { _x isKindOf "CAManBase" && { isNull objectParent _x } };
{
    if ( isNil { _x getVariable QGVAR(timeDead) } ) then { _x setVariable [QGVAR(timeDead), _time] };
} forEach _dead;

if ( !GETMGVAR(set_fallen,true) || { _sun < 0.5 } || { (values GVAR(storms)) findIf { (_x select 2) > 0 } >= 0 } ) exitWith { false };

private _config = [] call FUNC(getConfig);
private _fallen = _config get "fallen";
private _need = _fallen get "count";
private _quiet = _fallen get "quiettime";

private _candidates = _dead select { !(_x getVariable [QGVAR(isCounted), false]) && { _time - (_x getVariable QGVAR(timeDead)) >= _quiet } };
if ( count _candidates < _need ) exitWith { false };

private _circles = { "circle" in _x && { (_x get "circle" get "cause") isEqualTo "fallen" } } count (values GVAR(record));
if ( _circles >= _fallen get "circlesmax" ) exitWith { false };

// no cell around a place has heard anything for the quiet time
private _size = _config get "cellsize";
private _fnc_isQuiet = {
    params ["_place"];
    private _column = floor ((_place select 0) / _size);
    private _row = floor ((_place select 1) / _size);
    private _isQuiet = true;
    for "_cellX" from (_column - 1) to (_column + 1) do {
        for "_cellY" from (_row - 1) to (_row + 1) do {
            private _cell = GVAR(cells) get [_cellX, _cellY];
            if ( !isNil "_cell" && { _time - (_cell select 1) < _quiet } ) then { _isQuiet = false };
        };
    };
    _isQuiet
};

private _targets = [] call EFUNC(core_placement,getTargets);
private _reach = (_config get "radius") * (_config get "margin");
private _radius = _fallen get "radius";

private _isSent = false;
{
    if ( _x getVariable [QGVAR(isCounted), false] ) then { continue };
    private _near = _candidates inAreaArray [ASLToAGL getPosASL _x, _radius, _radius, 0, false];
    if ( count _near < _need ) then { continue };

    // the middle of them
    private _place = [0, 0, 0];
    { _place = _place vectorAdd getPosASL _x } forEach _near;
    _place = _place vectorMultiply (1 / count _near);

    // a place has its crows once
    if ( GVAR(fallen) findIf { _x distance2D _place < _fallen get "placedistance" } >= 0 ) then {
        { _x setVariable [QGVAR(isCounted), true] } forEach _near;
        continue
    };
    if (
        _targets findIf { _x distance2D _place <= _reach } < 0
        || { !([_place] call _fnc_isQuiet) }
        || { [_place] call FUNC(isBlocked) }
    ) then { continue };

    { _x setVariable [QGVAR(isCounted), true] } forEach _near;
    GVAR(fallen) pushBack _place;
    [_place, 0, 0, objNull, "fallen"] call FUNC(addCircle);
    _isSent = true;
    break
} forEach _candidates;

_isSent
