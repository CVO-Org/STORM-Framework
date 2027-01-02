#include "..\script_component.hpp"

/*
* Author: Zorn
* onApply of the effect "debris": stores the values of the slot. The objects come from storm_fx_debris_fnc_update.
*
* Notes:
* - storm_fx_debris_axis is the way that all objects of a storm have in common, see storm_fx_debris_fnc_getAxis.
* - storm_fx_debris_slots holds slot ID -> [values of the effect preset, CBA_missionTime of the last update, CBA_missionTime of the start].
*
* Arguments:
* 0: Slot ID <STRING>
* 1: Effect preset <STRING>
*
* Return Value:
* None
*
* Example:
* ["debris_storm_fx_debris_Rocks", "storm_fx_debris_Rocks", 0, 1, 600] call storm_fx_debris_fnc_apply
*
* Public: No
*/

params ["_slot", "_name"];

private _values = [_name] call FUNC(getValues);
if ( count _values isEqualTo 0 ) exitWith {};

if ( isNil QGVAR(slots) ) then {
    GVAR(slots) = createHashMap;
    GVAR(axis) = [random 360, random 1, random 1, random 1];
};

// the time goes on for a slot that is already there
(GVAR(slots) getOrDefault [_slot, [nil, CBA_missionTime, CBA_missionTime]]) params ["", "_lastUpdate", "_start"];
GVAR(slots) set [_slot, [_values, _lastUpdate, _start]];
