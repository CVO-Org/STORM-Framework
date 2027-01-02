#include "..\script_component.hpp"

/*
* Author: Zorn
* onUpdate of the effect "leafabscission", on the server: stores the intensity for the loop of the addon.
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
* ["leafabscission", "storm_fx_leafabscission_Wind", 0.5] call storm_fx_leafabscission_fnc_update
*
* Public: No
*/

params ["_slot", "", "_intensity"];

// the slot doesn't exist if the preset was rejected
private _data = GETMGVAR(slots,createHashMap) getOrDefault [_slot, []];
if ( _data isEqualTo [] ) exitWith {};

_data set [2, _intensity];
