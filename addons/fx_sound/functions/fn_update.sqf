#include "..\script_component.hpp"

/*
* Author: Zorn
* onUpdate of the effect "sound": stores the intensity. The timer of the slot uses it, also in the middle of a pause.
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
* ["sound_storm_fx_sound_WindLong", "storm_fx_sound_WindLong", 0.5] call storm_fx_sound_fnc_update
*
* Public: No
*/

params ["_slot", "", "_intensity"];

// the slot doesn't exist if the preset has no sound to play
private _data = GETMGVAR(slots,createHashMap) getOrDefault [_slot, createHashMap];
if ( count _data isEqualTo 0 ) exitWith {};

_data set ["intensity", _intensity];
