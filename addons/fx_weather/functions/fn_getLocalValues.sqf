#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: calculates gusts, waves, lightnings and humidity at a given time of the running transition.
*
* Arguments:
* 0: Time <NUMBER>
*
* Return Value:
* Only the values that the storm changes <HASHMAP>
*
* Example:
* [CBA_missionTime] call storm_fx_weather_fnc_getLocalValues
*
* Public: No
*/

params ["_time"];

private _start = GVAR(localTransition) get "start";
private _timeStart = GVAR(localTransition) get "timeStart";
private _timeEnd = GVAR(localTransition) get "timeEnd";

private _values = createHashMap;
{
    // also covers a duration of 0, which linearConversion can't divide by
    private _value = if ( _time >= _timeEnd ) then { _y } else { linearConversion [_timeStart, _timeEnd, _time, _start get _x, _y, true] };
    _values set [_x, _value];
} forEach (GVAR(localTransition) get "target");

_values
