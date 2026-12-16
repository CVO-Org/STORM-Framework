#include "..\script_component.hpp"

// seconds. ACE stores anything below 1 as an instant change
#define DURATION_MIN 5
#define DURATION_HOLD 1e6

/*
* Author: Zorn
* Server: changes the temperature shift of STORM in ACE. It comes on top of ACE's own temperature and the shifts of others.
*
* Notes:
* - ACE 3.21.3 and 3.21.4 lose the temperature as soon as a transition has finished, see WEATHER-ENGINE.md. So none of them may
*   ever finish: each one goes twice as far in twice the time, and is replaced halfway by a very long one that holds the value.
*   The same happens at 0, otherwise the next storm would fail. This also works with a fixed ACE.
*   Once STORM requires an ACE with https://github.com/acemod/ACE3/pull/11588, a plain call of ACE's function is enough:
*   https://github.com/CVO-Org/STORM-Framework/issues/121
* - If something else in the mission lets a change of its own finish, the temperature is lost anyway.
* - storm_fx_weather_temperature holds [start time, end time, from, to] while the shift isn't 0.
* - ACE updates the temperature once per interval, 60 seconds by default.
*
* Arguments:
* 0: Shift in degrees Celsius <NUMBER>
* 1: Duration in seconds <NUMBER>
*
* Return Value:
* None
*
* Example:
* [-15, 600] call storm_fx_weather_fnc_setTemperature
*
* Public: No
*/

params ["_to", "_duration"];

_duration = _duration max DURATION_MIN;

private _from = 0;
if ( !isNil QGVAR(temperature) ) then {
    GVAR(temperature) params ["_oldStart", "_oldEnd", "_oldFrom", "_oldTo"];
    _from = linearConversion [_oldStart, _oldEnd, CBA_missionTime, _oldFrom, _oldTo, true];
};

private _transition = [CBA_missionTime, CBA_missionTime + _duration, _from, _to];
GVAR(temperature) = _transition;

[_from + 2 * (_to - _from), 2 * _duration, QGVAR(temperature)] call ace_weather_fnc_setTemperatureShift;

[{
    params ["_transition"];
    CBA_missionTime >= (_transition select 1) || { (missionNamespace getVariable [QGVAR(temperature), []]) isNotEqualTo _transition }
}, {
    params ["_transition"];

    // a newer change has taken over
    if ( (missionNamespace getVariable [QGVAR(temperature), []]) isNotEqualTo _transition ) exitWith {};

    private _to = _transition select 3;
    [_to, DURATION_HOLD, QGVAR(temperature)] call ace_weather_fnc_setTemperatureShift;
    if ( _to isEqualTo 0 ) then { GVAR(temperature) = nil };
}, [_transition]] call CBA_fnc_waitUntilAndExecute;
