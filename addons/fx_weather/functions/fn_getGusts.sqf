#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: how strong the storm's own gusts are at a given time of the running transition. They aren't the engine's gusts,
* see storm_fx_weather_fnc_windLoop.
*
* Arguments:
* 0: Time <NUMBER> (default: CBA_missionTime)
*
* Return Value:
* 0..1, the value "gusts" of the preset times the intensity <NUMBER>
*
* Example:
* [] call storm_fx_weather_fnc_getGusts
*
* Public: No
*/

params [ ["_time", CBA_missionTime] ];

private _timeStart = GVAR(transition) get "timeStart";
private _timeEnd = GVAR(transition) get "timeEnd";

// also covers a duration of 0, which linearConversion can't divide by
if ( _time >= _timeEnd ) exitWith { GVAR(transition) get "gustTarget" };

linearConversion [_timeStart, _timeEnd, _time, GVAR(transition) get "gustStart", GVAR(transition) get "gustTarget", true]
