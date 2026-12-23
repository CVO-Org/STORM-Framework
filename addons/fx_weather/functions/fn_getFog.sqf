#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: calculates what the fog should be at a given time of the running transition.
* Its target is between the baseline and the preset, depending on the intensity.
*
* Notes:
* - Everything is mixed with the values that give the same density on a normal terrain. Only the result is changed for this terrain,
*   so a storm looks the same everywhere at any intensity, also on the way there. The fog from before the storm stays as it was.
*
* Arguments:
* 0: Time <NUMBER> (default: CBA_missionTime)
* 1: Values for this terrain, false for those of a normal one <BOOL> (default: true)
*
* Return Value:
* [density, decay, base altitude] for setFog <ARRAY>
*
* Example:
* [] call storm_fx_weather_fnc_getFog
*
* Public: No
*/

params [ ["_time", CBA_missionTime], ["_forTerrain", true] ];

private _factor = GVAR(fog) get "factor";

// the base altitude of a dynamic preset is relative to the players
private _preset = +(GVAR(fog) get "preset");
if ( GVAR(fog) get "dynamic" ) then { _preset set [2, (_preset select 2) + (GVAR(fog) get "altitude")] };

private _baseline = [GVAR(fogBaseline), 1 / _factor] call FUNC(correctFog);
private _target = [_baseline, _preset, GVAR(fog) get "intensity"] call FUNC(mixFog);

private _timeStart = GVAR(fog) get "timeStart";
private _timeEnd = GVAR(fog) get "timeEnd";
// also covers a duration of 0, which linearConversion can't divide by
private _part = if ( _time >= _timeEnd ) then { 1 } else { linearConversion [_timeStart, _timeEnd, _time, 0, 1, true] };
private _fog = [GVAR(fog) get "start", _target, _part] call FUNC(mixFog);

if ( !_forTerrain ) exitWith { _fog };
[_fog, _factor, GVAR(fog) get "altitude"] call FUNC(correctFog)
