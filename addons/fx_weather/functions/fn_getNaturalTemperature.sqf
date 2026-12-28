#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: the temperature that there would be without the storm: that of ACE without the shift of STORM.
*
* Notes:
* - ACE calculates its temperature only once per interval, and only the shift at that time is in it. So this calculates it now.
*
* Arguments:
* None
*
* Return Value:
* [degrees Celsius], [] without ACE's weather simulation <ARRAY>
*
* Example:
* [] call storm_fx_weather_fnc_getNaturalTemperature
*
* Public: No
*/

if ( isNil "ace_weather_fnc_updateTemperature" || { !(missionNamespace getVariable ["ace_weather_enabled", false]) } ) exitWith { [] };

[] call ace_weather_fnc_updateTemperature;
private _temperature = missionNamespace getVariable "ace_weather_currentTemperature";
if ( isNil "_temperature" ) exitWith { [] };

private _shift = 0;
if ( !isNil QGVAR(temperature) ) then {
    GVAR(temperature) params ["_start", "_end", "_from", "_to"];
    _shift = linearConversion [_start, _end, CBA_missionTime, _from, _to, true];
};

[_temperature - _shift]
