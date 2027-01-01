#include "..\script_component.hpp"

// m/s of the strongest gust for each m/s of wind, at gusts 1
#define GUST_FACTOR 0.4
// seconds from the start of the rise to the end of the fall
#define GUST_MIN 5
#define GUST_MAX 12
// most degrees a gust comes from the side
#define GUST_ANGLE 15

/*
* Author: Zorn
* Server: sets the wind every frame for the whole storm, with the storm's own gusts on top.
*
* Notes:
* - The engine's gusts are off while a storm sets the wind, see storm_fx_wind_fnc_apply. A gust of the engine can stay
*   for minutes after the storm, ours fade out with the transition.
* - Only the server calculates the gusts. setWind is global, so every machine gets the same wind.
* - storm_fx_wind_gust: [start, duration, strength 0..1, angle] of the current or next gust.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [storm_fx_wind_fnc_windLoop] call CBA_fnc_addPerFrameHandler
*
* Public: No
*/

private _time = CBA_missionTime;
private _wind = [_time] call FUNC(getWind);

if ( isNil QGVAR(gust) || { _time > (GVAR(gust) select 0) + (GVAR(gust) select 1) } ) then {
    private _pause = GVAR(transition) get "gustPause";
    GVAR(gust) = [
        _time + _pause * (0.5 + random 1),
        GUST_MIN + random (GUST_MAX - GUST_MIN),
        0.4 + random 0.6,
        random (2 * GUST_ANGLE) - GUST_ANGLE
    ];
};

GVAR(gust) params ["_gustStart", "_duration", "_strength", "_angle"];
private _phase = (_time - _gustStart) / _duration;
private _speed = vectorMagnitude _wind;

// smooth rise and fall. Without wind there is no direction for a gust
if ( _phase > 0 && { _speed > 0.1 } ) then {
    private _size = ([_time] call FUNC(getGusts)) * GUST_FACTOR * _strength * (sin (180 * _phase)) ^ 2;
    _wind params ["_east", "_north"];
    private _gust = [_east * cos _angle - _north * sin _angle, _east * sin _angle + _north * cos _angle, 0] vectorMultiply _size;
    _wind = _wind vectorAdd _gust;
};

// locked, otherwise the engine changes it again
setWind [_wind select 0, _wind select 1, true];
