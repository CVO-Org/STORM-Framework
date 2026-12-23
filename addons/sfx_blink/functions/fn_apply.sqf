#include "..\script_component.hpp"

/*
* Author: Zorn
* onApply of the effect "blink": stores the preset of a slot and starts the timer. The storm drives the eye irritation
* through the slot, the timer decides when the player blinks.
*
* Notes:
* - storm_sfx_blink_slots holds slot ID -> HashMap with the values of the slot. Normally there is only the slot "blink".
*
* Arguments:
* 0: Slot ID <STRING>
* 1: Effect preset <STRING>
* 2: Intensity right now <NUMBER>
*
* Return Value:
* None
*
* Example:
* ["blink", "storm_sfx_blink_Sand", 0, 1, 600] call storm_sfx_blink_fnc_apply
*
* Public: No
*/

params ["_slot", "_name", "_intensity"];

if ( isNil QGVAR(slots) ) then { GVAR(slots) = createHashMap };

GVAR(slots) set [_slot, createHashMapFromArray [
    ["preset",    [_name] call FUNC(getValues)],
    ["intensity", _intensity]
]];

[] call FUNC(startTick);
