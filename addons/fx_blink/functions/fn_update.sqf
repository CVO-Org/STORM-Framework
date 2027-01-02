#include "..\script_component.hpp"

/*
* Author: Zorn
* onUpdate of the effect "blink": stores the intensity for the timer.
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
* ["blink", "storm_sfx_blink_Sand", 0.5] call storm_sfx_blink_fnc_update
*
* Public: No
*/

params ["_slot", "", "_intensity"];

private _data = GETMGVAR(slots,createHashMap) getOrDefault [_slot, []];
if ( _data isNotEqualTo [] ) then { _data set [2, _intensity] };
