#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: returns whether a place is in a zone where the server puts no flock by itself, and where no flock flees to. A flock
* that a module or a script sets is not asked: it can be anywhere.
*
* Notes:
* - storm_fx_avifauna_zones holds the zones: [centre, radius in metres or 0 for the whole map, time when it ends or -1 for none,
*   [module or object that it ends with] or []], see storm_fx_avifauna_fnc_removeFlocks.
* - A zone whose time is up, or whose module was deleted, is dropped here.
*
* Arguments:
* 0: Position <ARRAY>
*
* Return Value:
* The place is in a zone <BOOL>
*
* Example:
* [getPosASL player] call storm_fx_avifauna_fnc_isBlocked
*
* Public: No
*/

params ["_position"];

if ( GVAR(zones) isEqualTo [] ) exitWith { false };

private _time = CBA_missionTime;
GVAR(zones) = GVAR(zones) select {
    _x params ["", "", "_timeEnd", "_objects"];
    _objects findIf { isNull _x } < 0 && { _timeEnd < 0 || { _time < _timeEnd } }
};

GVAR(zones) findIf {
    _x params ["_center", "_radius"];
    _radius <= 0 || { _position distance2D _center <= _radius }
} >= 0
