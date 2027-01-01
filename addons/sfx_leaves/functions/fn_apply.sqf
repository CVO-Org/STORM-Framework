#include "..\script_component.hpp"

/*
* Author: Zorn
* onApply of the effect "leaves", on the server: stores the preset of the slot. The trees come from the loop of the
* addon, which also serves the background setting and the modules.
*
* Notes:
* - storm_sfx_leaves_slots holds slot ID -> [effect preset, values, intensity].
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
* ["leaves", "storm_sfx_leaves_Storm", 0, 1, 600] call storm_sfx_leaves_fnc_apply
*
* Public: No
*/

params ["_slot", "_name", "_intensity"];

private _values = [_name] call FUNC(getValues);
if ( count _values isEqualTo 0 ) exitWith {};

if ( isNil QGVAR(slots) ) then { GVAR(slots) = createHashMap };
GVAR(slots) set [_slot, [_name, _values, _intensity]];

[PLACES] call EFUNC(core_placement,startLoop);
