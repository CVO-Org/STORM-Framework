#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: sends a flock that circles on its way to the ring around its place, or around where its object is now. Every
* machine gets the flight, see the pattern "circle" of storm_fx_avifauna_fnc_getPosition.
*
* Notes:
* - The flight lasts CIRCLE_TIME seconds, which is longer than any mission: the server sends the next flight itself, so the
*   birds of a machine are never deleted in between.
* - The centre is the home of the flock while it circles. A helper object of the server goes there too.
*
* Arguments:
* 0: Flock with the key "circle", see storm_fx_avifauna_fnc_addCircle <HASHMAP>
* 1: Position ASL it comes from <ARRAY> (default: where it is)
*
* Return Value:
* The flight <ARRAY>
*
* Example:
* [_flock] call storm_fx_avifauna_fnc_sendCircle
*
* Public: No
*/

params ["_flock", "_from"];

private _circle = _flock get "circle";
private _target = _circle get "target";
private _height = _circle get "height";
private _time = CBA_missionTime;

if ( isNil "_from" ) then {
    _from = [_flock get "position", _flock get "flight", _flock get "seed", _time] call FUNC(getPosition);
};
private _centre = if ( _target isEqualType objNull ) then { getPosASL _target } else { +_target };
private _position = _centre vectorAdd [0, 0, _height];
private _flight = ["circle", _from, _centre, _time, CIRCLE_TIME, _height];

_flock set ["flight", _flight];
_flock set ["home", _centre];
_flock set ["homePosition", _position];
_flock set ["place", _centre];
_flock set ["position", _position];
_flock set ["level", 0];
_flock set ["mood", "uneasy"];
_flock set ["isHidden", false];
_circle set ["timeSent", _time];

// the message tells every machine at once, the namespace tells those that join later
[QGVAR(takeOff), [FLOCK_NAME(_flock get "id"), [_flock] call FUNC(publish)]] call CBA_fnc_globalEvent;

private _helper = GVAR(helpers) getOrDefault [_flock get "id", objNull];
if ( !isNull _helper ) then { _helper setPosATL ASLToATL _centre };

_flight
