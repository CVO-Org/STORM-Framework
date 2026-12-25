#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: calculates what a weather value should be at a given time of the running transition.
* If the rain parameters change, rain is at 0 in the middle third, so nobody sees the switch.
*
* Arguments:
* 0: "rain", "gusts", "waves", "lightnings", "humidity" or "wind" <STRING>
* 1: Time <NUMBER> (default: CBA_missionTime)
*
* Return Value:
* Value, see storm_fx_weather_fnc_getCurrent <NUMBER, ARRAY>
*
* Example:
* ["rain"] call storm_fx_weather_fnc_getValue
*
* Public: No
*/

params [ "_key", ["_time", CBA_missionTime] ];

private _start = (GVAR(transition) get "start") get _key;
private _target = (GVAR(transition) get "target") get _key;
private _timeStart = GVAR(transition) get "timeStart";
private _timeEnd = GVAR(transition) get "timeEnd";

// also covers a duration of 0, which linearConversion can't divide by
if ( _time >= _timeEnd ) exitWith { _target };

if ( _key isEqualTo "wind" ) exitWith {
    vectorLinearConversion [_timeStart, _timeEnd, _time, _start, _target, true]
};

if ( _key isEqualTo "rain" && { GVAR(transition) get "switchRain" } ) exitWith {
    private _third = (_timeEnd - _timeStart) / 3;
    if ( _time < _timeStart + 1.5 * _third ) then {
        linearConversion [_timeStart, _timeStart + _third, _time, _start, 0, true]
    } else {
        linearConversion [_timeEnd - _third, _timeEnd, _time, 0, _target, true]
    }
};

linearConversion [_timeStart, _timeEnd, _time, _start, _target, true]
