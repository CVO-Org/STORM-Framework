#include "..\script_component.hpp"

/*
* Author: Zorn
* onUpdate of the effects "blowing" and "plumes", on the server: stores the intensity for the next run of the loop.
*
* Arguments:
* 0: Slot ID <STRING>
* 1: Effect preset <STRING>
* 2: Current intensity <NUMBER>
*
* Return Value:
* None
*
* Example:
* ["blowing_storm_sfx_blowing_SandStreamers", "storm_sfx_blowing_SandStreamers", 0.5] call storm_sfx_blowing_fnc_update
*
* Public: No
*/

params ["_slot", "", "_intensity"];

// the slot doesn't exist if the preset was rejected
private _data = GETMGVAR(slots,createHashMap) getOrDefault [_slot, []];
if ( _data isEqualTo [] ) exitWith {};

_data set [2, _intensity];
