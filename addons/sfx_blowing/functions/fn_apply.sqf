#include "..\script_component.hpp"

/*
* Author: Zorn
* onApply of the effects "blowing" and "plumes", on the server: stores the preset of the slot. The spots come from the loop of core_placement.
*
* Notes:
* - storm_sfx_blowing_slots holds slot ID -> [effect preset, values, intensity], for both effects.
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
* ["blowing_storm_sfx_blowing_SandStreamers", "storm_sfx_blowing_SandStreamers", 0, 1, 600] call storm_sfx_blowing_fnc_apply
*
* Public: No
*/

params ["_slot", "_name", "_intensity"];

private _values = [_name] call FUNC(getValues);
if ( count _values isEqualTo 0 ) exitWith {};

if ( isNil QGVAR(slots) ) then { GVAR(slots) = createHashMap };
GVAR(slots) set [_slot, [_name, _values, _intensity]];

[[STREAMERS, PLUMES] select ((_values get "effect") == EFFECT_PLUMES)] call EFUNC(core_placement,startLoop);
