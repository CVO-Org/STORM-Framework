#include "..\script_component.hpp"

/*
* Author: Zorn
* The usable effect presets of one effect, for the choice in the dialog. Those that the editor added itself are left out.
*
* Arguments:
* 0: Effect, class in CfgStorm_Effects <STRING>
*
* Return Value:
* Class names, sorted <ARRAY>
*
* Example:
* ["fog"] call storm_editor_fnc_effectPresets
*
* Public: No
*/

params [ ["_effect", "", [""]] ];

if ( isNil QGVAR(presetCache) ) then { GVAR(presetCache) = createHashMap };
private _key = toLowerANSI _effect;
if ( _key in GVAR(presetCache) ) exitWith { GVAR(presetCache) get _key };

private _presets = (["CfgStorm_EffectPresets"] call EFUNC(core,listPresets)) apply { _x select 0 } select {
    !("storm_editor_" in toLowerANSI _x)
    && { toLowerANSI ((["CfgStorm_EffectPresets", _x] call EFUNC(core,loadClass)) getOrDefault ["effect", ""]) isEqualTo _key }
};
_presets sort true;

GVAR(presetCache) set [_key, _presets];
_presets
