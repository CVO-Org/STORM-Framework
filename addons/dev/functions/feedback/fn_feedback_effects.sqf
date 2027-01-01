#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The effect types a storm preset really uses: a class with presets whose effect is loaded. New effects appear by themselves,
* with their class name until they have a text in the list below.
*
* Without the AI: there is no enemy in this mission to rate it with.
*
* Arguments:
* 0: Storm preset <STRING>
*
* Return Value:
* [effect class, text] per effect, sorted by class <ARRAY>
*
* Example:
* ["storm_presets_Sandstorm"] call storm_dev_fnc_feedback_effects;
*
* Public: No
*/

// effects that can't be rated here, in lower case
#define NOT_RATED ["ai_skill"]

params ["_name"];

private _preset = ["CfgStorm_Presets", _name] call EFUNC(core,getPreset);
private _effects = keys _preset select {
    private _values = _preset get _x;
    !(toLowerANSI _x in NOT_RATED)
    && { _values isEqualType createHashMap }
    && { ([_values get "presets"] param [0, [], [[]]]) isNotEqualTo [] }
    && { isClass (configFile >> "CfgStorm_Effects" >> _x) || { isClass (missionConfigFile >> "CfgStorm_Effects" >> _x) } }
};
_effects sort true;

private _texts = createHashMapFromArray [
    ["weather", LLSTRING(feedback_effect_weather)],
    ["fog", LLSTRING(feedback_effect_fog)],
    ["particle", LLSTRING(feedback_effect_particle)],
    ["sound", LLSTRING(feedback_effect_sound)],
    ["post", LLSTRING(feedback_effect_post)],
    ["blink", LLSTRING(feedback_effect_blink)],
    ["lightning", LLSTRING(feedback_effect_lightning)],
    ["interference", LLSTRING(feedback_effect_interference)]
];
_effects apply { [_x, _texts getOrDefault [toLowerANSI _x, _x]] }
