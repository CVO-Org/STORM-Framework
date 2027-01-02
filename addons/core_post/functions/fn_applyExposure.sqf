#include "..\script_component.hpp"

/*
* Author: Zorn
* onApply and onUpdate of the effect "exposure": stores how dark it gets, and starts the per-frame handler.
*
* Notes:
* - storm_core_post_exposures holds slot ID -> how many times darker <NUMBER>. It only exists while there is one.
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
* ["exposure", "storm_presets_Exposure_Dark", 1] call storm_core_post_fnc_applyExposure
*
* Public: No
*/

params ["_slot", "_name", "_intensity"];

private _darken = (["CfgStorm_EffectPresets", _name] call EFUNC(core,getPreset)) getOrDefault ["darken", 1];

if ( isNil QGVAR(exposures) ) then {
    GVAR(exposures) = createHashMap;
    GVAR(exposure) = 1;
    [FUNC(tickExposure), 0] call CBA_fnc_addPerFrameHandler;
};
GVAR(exposures) set [_slot, 1 + (_darken - 1) * _intensity];
