/*
* Author: Zorn
* The effect types a storm preset really uses: a class with presets whose effect is loaded. New effects appear by themselves,
* with their class name until stringtable.xml has a text STR_feedback_effect_<class>.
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
* ["storm_presets_Sandstorm"] call feedback_fnc_effects;
*
* Public: No
*/

// effects that can't be rated here, in lower case
#define NOT_RATED ["ai_skill"]

params ["_name"];

private _preset = ["CfgStorm_Presets", _name] call storm_core_fnc_getPreset;
private _effects = keys _preset select {
    private _values = _preset get _x;
    !(toLowerANSI _x in NOT_RATED)
    && { _values isEqualType createHashMap }
    && { ([_values get "presets"] param [0, [], [[]]]) isNotEqualTo [] }
    && { isClass (configFile >> "CfgStorm_Effects" >> _x) || { isClass (missionConfigFile >> "CfgStorm_Effects" >> _x) } }
};
_effects sort true;

_effects apply {
    private _key = "STR_feedback_effect_" + _x;
    [_x, if ( isLocalized _key ) then { localize _key } else { _x }]
}
