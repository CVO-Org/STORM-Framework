#include "..\script_component.hpp"

// seconds between two checks
#define INTERVAL 60
// degrees that the temperature may be off
#define TOLERANCE 0.5

/*
* Author: Zorn
* Server: keeps the temperature within the limits of the preset during a long storm. It changes with the time of day and the clouds.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_fx_weather_fnc_updateTemperature
*
* Public: No
*/

if ( CBA_missionTime < GVAR(transition) get "temperatureCheck" ) exitWith {};
GVAR(transition) set ["temperatureCheck", CBA_missionTime + INTERVAL];

private _preset = GVAR(transition) get "preset";
if ( ["temperaturemax", "temperaturemin"] findIf { (_preset getOrDefault [_x, ""]) isEqualType 0 } < 0 ) exitWith {};

private _target = GVAR(transition) get "target";
private _shift = [_preset, GVAR(transition) get "intensity", [] call FUNC(getNaturalTemperature)] call FUNC(getTemperatureShift);
if ( abs (_shift - (_target get "temperature")) < TOLERANCE ) exitWith {};

_target set ["temperature", _shift];
[_shift, ((GVAR(transition) get "timeEnd") - CBA_missionTime) max INTERVAL] call FUNC(setTemperature);
