#include "..\script_component.hpp"

/*
* Author: Zorn
* Calculates the engine's gusts on this machine at a given time of the running transition.
*
* Arguments:
* 0: Time <NUMBER>
*
* Return Value:
* 0..1 <NUMBER>
*
* Example:
* [CBA_missionTime] call storm_fx_wind_fnc_getEngineGusts
*
* Public: No
*/

params ["_time"];

private _timeEnd = GVAR(engineGusts) get "timeEnd";

// also covers a duration of 0, which linearConversion can't divide by
if ( _time >= _timeEnd ) exitWith { GVAR(engineGusts) get "target" };

linearConversion [GVAR(engineGusts) get "timeStart", _timeEnd, _time, GVAR(engineGusts) get "start", GVAR(engineGusts) get "target", true]
