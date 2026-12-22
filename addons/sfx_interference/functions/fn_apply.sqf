#include "..\script_component.hpp"

/*
* Author: Zorn
* onApply of the effect "interference": stores the preset. The update right after it changes the compass.
*
* Arguments:
* 0: Slot ID <STRING>
* 1: Effect preset <STRING>
*
* Return Value:
* None
*
* Example:
* ["interference", "storm_sfx_interference_Heavy", 0, 1, 600] call storm_sfx_interference_fnc_apply
*
* Public: No
*/

params ["", "_name"];

// a preset in a mission may leave out values: start with a copy of the base class, then overwrite it
private _preset = +(["CfgStorm_EffectPresets", QGVAR(base)] call EFUNC(core,loadClass));
_preset merge [["CfgStorm_EffectPresets", _name] call EFUNC(core,getPreset), true];

GVAR(preset) = _preset;
