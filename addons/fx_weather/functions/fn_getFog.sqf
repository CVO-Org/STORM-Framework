#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: calculates what the fog should be at a given time of the running transition.
* Its target is between the baseline and the preset, depending on the intensity.
*
* Arguments:
* 0: Time <NUMBER> (default: CBA_missionTime)
*
* Return Value:
* [density, decay, base altitude] for setFog <ARRAY>
*
* Example:
* [] call storm_fx_weather_fnc_getFog
*
* Public: No
*/

params [ ["_time", CBA_missionTime] ];

// the base altitude of a dynamic preset is relative to the players
private _preset = +(GVAR(fog) get "preset");
if ( GVAR(fog) get "dynamic" ) then { _preset set [2, (_preset select 2) + (GVAR(fog) get "altitude")] };

private _target = [GVAR(fogBaseline), _preset, GVAR(fog) get "intensity"] call FUNC(mixFog);

private _timeStart = GVAR(fog) get "timeStart";
private _timeEnd = GVAR(fog) get "timeEnd";
// also covers a duration of 0, which linearConversion can't divide by
if ( _time >= _timeEnd ) exitWith { _target };

[GVAR(fog) get "start", _target, linearConversion [_timeStart, _timeEnd, _time, 0, 1, true]] call FUNC(mixFog)
