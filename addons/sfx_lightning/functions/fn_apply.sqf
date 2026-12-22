#include "..\script_component.hpp"

/*
* Author: Zorn
* onApply of the effect "lightning": stores the values of the slot. The strikes come from storm_sfx_lightning_fnc_update.
*
* Notes:
* - storm_sfx_lightning_slots holds slot ID -> [values of the effect preset, CBA_missionTime of the last update].
*
* Arguments:
* 0: Slot ID <STRING>
* 1: Effect preset <STRING>
*
* Return Value:
* None
*
* Example:
* ["lightning_storm_sfx_lightning_NonLethal", "storm_sfx_lightning_NonLethal", 0, 1, 600] call storm_sfx_lightning_fnc_apply
*
* Public: No
*/

params ["_slot", "_name"];

private _values = [_name] call FUNC(getValues);
if ( count _values isEqualTo 0 ) exitWith {};

if ( isNil QGVAR(slots) ) then { GVAR(slots) = createHashMap };

// the time goes on for a slot that is already there
private _lastUpdate = (GVAR(slots) getOrDefault [_slot, [nil, CBA_missionTime]]) select 1;
GVAR(slots) set [_slot, [_values, _lastUpdate]];
