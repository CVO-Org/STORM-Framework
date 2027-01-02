#include "..\script_component.hpp"

/*
* Author: Zorn
* Server, with every run of storm_fx_avifauna_fnc_serverTick: keeps a flock that circles. The circle ends when its time is
* over or its object is gone, and a circle over an object follows it.
*
* Notes:
* - A storm that this flock would flee from, to a retreat or out of the area (storm_fx_avifauna_fnc_getStorm), drives the
*   crows out of the area for good: they have no home to wait in.
*
* Arguments:
* 0: Flock with the key "circle", see storm_fx_avifauna_fnc_addCircle <HASHMAP>
*
* Return Value:
* None
*
* Example:
* [_flock] call storm_fx_avifauna_fnc_updateCircle
*
* Public: No
*/

params ["_flock"];

private _circle = _flock get "circle";
private _target = _circle get "target";
private _timeEnd = _circle get "timeEnd";
private _time = CBA_missionTime;

if ( (_target isEqualType objNull && { isNull _target }) || { _timeEnd >= 0 && { _time >= _timeEnd } } ) exitWith {
    [_flock] call FUNC(endCircle);
};

// a storm sends it out of the area, with the wind
if ( ([_flock] call FUNC(getStorm)) > 0 ) exitWith {
    private _place = [_flock get "position", _flock get "flight", _flock get "seed", _time] call FUNC(getPosition);
    [_flock, 4, _place vectorDiff ((vectorNormalized wind) vectorMultiply 100), false] call FUNC(takeOff);
};

// its object has moved on
if ( _target isEqualType objNull ) then {
    private _config = ([] call FUNC(getConfig)) get "circle";
    if (
        (getPosASL _target) distance2D (_flock get "home") > _config get "movedistance"
        && { _time - (_circle get "timeSent") >= _config get "movetime" }
    ) then { [_flock] call FUNC(sendCircle) };
};
