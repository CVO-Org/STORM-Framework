#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: calculates the wind at a given time of the running transition, without the storm's own gusts.
*
* Arguments:
* 0: Time <NUMBER> (default: CBA_missionTime)
*
* Return Value:
* Wind in m/s <ARRAY>
*
* Example:
* [] call storm_fx_wind_fnc_getWind
*
* Public: No
*/

params [ ["_time", CBA_missionTime] ];

private _timeEnd = GVAR(transition) get "timeEnd";

// also covers a duration of 0, which vectorLinearConversion can't divide by
if ( _time >= _timeEnd ) exitWith { GVAR(transition) get "target" };

vectorLinearConversion [GVAR(transition) get "timeStart", _timeEnd, _time, GVAR(transition) get "start", GVAR(transition) get "target", true]
