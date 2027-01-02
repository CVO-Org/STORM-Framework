#include "..\script_component.hpp"

/*
* Author: Zorn
* onUpdate of the effect "fires", on the server: stores the intensity for the next run of the loop.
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
* ["fires", "storm_sfx_fires_Firestorm", 0.5] call storm_sfx_fires_fnc_update
*
* Public: No
*/

params ["_slot", "", "_intensity"];

// the slot doesn't exist if the preset was rejected
private _data = GETMGVAR(slots,createHashMap) getOrDefault [_slot, []];
if ( _data isEqualTo [] ) exitWith {};

_data set [2, _intensity];
