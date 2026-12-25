/*
* Author: Zorn
* The temperature of the air and how much of it comes from the storm, only for storms that change it.
*
* Arguments:
* None
*
* Return Value:
* Text, "" without ACE Weather or while the storm doesn't change the temperature <STRING>
*
* Example:
* call feedback_fnc_getTemperature;
*
* Public: No
*/

private _transition = missionNamespace getVariable ["storm_fx_weather_temperature", []];
if ( _transition isEqualTo [] || { isNil "ace_weather_currentTemperature" } || { isNil "ace_weather_temperatureShift" } ) exitWith { "" };

// ACE calculates it only once a minute, too slow to watch it change
if ( diag_tickTime > feedback_temperatureNext ) then {
    feedback_temperatureNext = diag_tickTime + 1;
    [] call ace_weather_fnc_updateTemperature;
};

_transition params ["_start", "_end", "_from", "_to"];
private _shift = linearConversion [_start, _end, CBA_missionTime, _from, _to, true];
format [localize "STR_feedback_temperature", ace_weather_currentTemperature toFixed 1, (["", "+"] select (_shift > 0)) + (_shift toFixed 1)]
