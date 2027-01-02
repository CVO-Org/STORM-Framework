#include "..\script_component.hpp"

/*
* Author: Zorn
* onApply of the effect "avifauna", on the server: stores the preset of the slot. What the flocks do with it comes from the run
* of the server, see storm_fx_avifauna_fnc_getStorm.
*
* Notes:
* - storm_fx_avifauna_storms holds slot ID -> [effect preset, values, intensity].
* - The storm doesn't make flocks: while the birds are off, nothing happens.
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
* ["avifauna", "storm_fx_avifauna_Scare", 0, 1, 600] call storm_fx_avifauna_fnc_apply
*
* Public: No
*/

params ["_slot", "_name", "_intensity"];

// logs the reason itself
private _preset = ["CfgStorm_EffectPresets", _name] call EFUNC(core,getPreset);
if ( count _preset isEqualTo 0 ) exitWith {};

if ( (_preset getOrDefault ["effect", ""]) != "avifauna" ) exitWith {
    WARNING_1("Effect preset '%1' rejected: it doesn't belong to the effect 'avifauna'",_name);
};

// values that a preset of a mission leaves out come from the base class
private _values = +(["CfgStorm_EffectPresets", QGVAR(base)] call EFUNC(core,loadClass));
_values merge [_preset, true];

GVAR(storms) set [_slot, [_name, _values, _intensity]];
