#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns where a flock is at a time: where it sits, or the point of its flight. Every machine and the server get the same place,
* because it only depends on the value of the flock and the time.
*
* Arguments:
* 0: Value of the flock, see storm_fx_avifauna_fnc_publish <ARRAY>
* 1: Time <NUMBER> (default: CBA_missionTime)
*
* Return Value:
* Position ASL <ARRAY>
*
* Example:
* [storm_fx_avifauna_flocks getVariable "flock_1"] call storm_fx_avifauna_fnc_getPosition
*
* Public: No
*/

params ["_value", ["_time", CBA_missionTime]];
_value params FLOCK_PARAMS;

_position
