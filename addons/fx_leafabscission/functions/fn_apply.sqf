#include "..\script_component.hpp"

/*
* Author: Zorn
* onApply of the effect "leafabscission", on the server: stores the preset of the slot. The trees come from the loop of the
* addon, which also serves the background setting and the modules.
*
* Notes:
* - storm_fx_leafabscission_slots holds slot ID -> [effect preset, values, intensity].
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
* ["leafabscission", "storm_fx_leafabscission_Wind", 0, 1, 600] call storm_fx_leafabscission_fnc_apply
*
* Public: No
*/

params ["_slot", "_name", "_intensity"];

private _values = [_name] call FUNC(getValues);
if ( count _values isEqualTo 0 ) exitWith {};

if ( isNil QGVAR(slots) ) then { GVAR(slots) = createHashMap };
GVAR(slots) set [_slot, [_name, _values, _intensity]];

[PLACES] call EFUNC(core_placement,startLoop);
