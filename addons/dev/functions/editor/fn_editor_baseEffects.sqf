#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The effects of a storm preset as the editor keeps them: every loaded effect with its presets and coef. Effects that the storm
* doesn't use have no presets.
*
* Arguments:
* 0: Storm preset <STRING>
*
* Return Value:
* Effect, as in CfgStorm_Effects -> HashMap with "presets" (names as in the config) and "coef" <HASHMAP>
*
* Example:
* ["storm_presets_Sandstorm"] call storm_dev_fnc_editor_baseEffects
*
* Public: No
*/

params [ ["_storm", "", [""]] ];

private _preset = ["CfgStorm_Presets", _storm] call EFUNC(core,loadClass);
private _effects = createHashMap;
{
    private _effect = configName _x;
    private _group = _preset getOrDefault [toLowerANSI _effect, createHashMap];
    private _presets = [_group getOrDefault ["presets", []]] param [0, [], [[]]];
    // the names as in the config, so a comparison with the base storm doesn't depend on how they were written
    _presets = _presets apply {
        private _class = ["CfgStorm_EffectPresets", _x] call EFUNC(core,loadClass);
        _class getOrDefault ["classname", _x]
    };
    _effects set [_effect, createHashMapFromArray [
        ["presets", _presets],
        ["coef", [_group getOrDefault ["coef", 1]] param [0, 1, [0]]]
    ]];
} forEach ("true" configClasses (configFile >> "CfgStorm_Effects"));

_effects
