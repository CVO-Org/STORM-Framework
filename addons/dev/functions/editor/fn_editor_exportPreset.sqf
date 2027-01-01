#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Copies a storm of a mission as editor text to the clipboard, so the preset editor can import it. Run it in the mission, for
* example in the debug console. See "Extending the editor" in extras\design\DESIGN.md.
*
* Notes:
* - The editor only knows the presets of the mods. So the storm starts from the nearest storm of a mod, and each effect preset of
*   the mission becomes the nearest preset of a mod with the values that differ from it.
* - Nearest: the class it inherits from in the config, if that is one of a mod, or the one it was added from by script
*   (storm_core_fnc_addEffectPreset, storm_core_fnc_addStormPreset). Otherwise the preset of a mod of the same effect with the
*   fewest different values, and for a storm the first storm of a mod.
* - Values the preset of the mod doesn't have, and fixed values, can't be changed in the editor and are left out. So the
*   fallback prefers a preset with the same fixed values (cloudlet, sounds, type of post-processing).
* - Only presets and storms of a mod with scope 2: the editor doesn't use base classes.
* - In multiplayer only the server can write to the clipboard. On a client, copy the return value from the debug console.
* - Each preset of a mod at most once per effect: two stackable presets from the same parent would share their values in the
*   editor. The second one gets the next nearest preset.
*
* Arguments:
* 0: Storm preset, not case-sensitive: from the mission, a mod or added by script <STRING>
* 1: Copy to the clipboard <BOOL> (default: true)
*
* Return Value:
* Editor text, empty if the storm doesn't exist <STRING>
*
* Example:
* ["myMission_Sandstorm"] call storm_dev_fnc_editor_exportPreset
*
* Public: Yes
*/

params [ ["_storm", "", [""]], ["_copy", true, [true]] ];

private _preset = ["CfgStorm_Presets", _storm] call EFUNC(core,loadClass);
if ( count _preset isEqualTo 0 ) exitWith {
    WARNING_1("Storm '%1' can't be exported: it doesn't exist",_storm);
    ""
};
_storm = _preset get "classname";

// a usable class of a mod: scope 2
private _fnc_isMod = {
    params ["_root", "_name"];
    getNumber (configFile >> _root >> _name >> "scope") isEqualTo 2
};
// the nearest usable class of a mod in the config inheritance of the mission, or ""
private _fnc_modParent = {
    params ["_root", "_name"];
    if ( [_root, _name] call _fnc_isMod ) exitWith { configName (configFile >> _root >> _name) };
    private _class = missionConfigFile >> _root >> _name;
    private _found = "";
    while { isClass _class } do {
        if ( [_root, configName _class] call _fnc_isMod ) exitWith { _found = configName (configFile >> _root >> configName _class) };
        _class = inheritsFrom _class;
    };
    _found
};

// values of a preset that the editor can change: [entry, value] of every non-fixed entry with a definition
private _fnc_changeable = {
    params ["_effect", "_values"];
    private _entries = (["CfgStorm_Effects", _effect] call EFUNC(core,loadClass)) getOrDefault ["entries", createHashMap];
    (keys _values) select {
        private _definition = _entries getOrDefault [_x, createHashMap];
        count _definition > 0 && { (_definition getOrDefault ["fixed", 0]) isNotEqualTo 1 }
    } apply { [_x, _values get _x] }
};
// fallback: fewer is nearer. A different fixed value counts much more, it can't be changed in the editor
private _fnc_distance = {
    params ["_effect", "_values", "_candidate"];
    private _entries = (["CfgStorm_Effects", _effect] call EFUNC(core,loadClass)) getOrDefault ["entries", createHashMap];
    private _distance = 0;
    {
        private _definition = _entries getOrDefault [_x, createHashMap];
        if ( count _definition isEqualTo 0 ) then { continue };
        if ( !(_x in _candidate) || { (_values get _x) isNotEqualTo (_candidate get _x) } ) then {
            _distance = _distance + ([1, 100] select ((_definition getOrDefault ["fixed", 0]) isEqualTo 1));
        };
    } forEach keys _values;
    _distance
};
private _fnc_differences = {
    params ["_effect", "_values", "_modValues"];
    ([_effect, _values] call _fnc_changeable) select { !((_x select 0) in _modValues) || { (_x select 1) isNotEqualTo (_modValues get (_x select 0)) } }
};

// the base storm
private _base = ["CfgStorm_Presets", _storm] call _fnc_modParent;
if ( _base isEqualTo "" ) then { _base = _preset getOrDefault ["addedfrom", ""] };
if ( _base isEqualTo "" || { !(["CfgStorm_Presets", _base] call _fnc_isMod) } ) then {
    _base = configName (("getNumber (_x >> 'scope') isEqualTo 2" configClasses (configFile >> "CfgStorm_Presets")) param [0, configNull]);
};
private _baseValues = [configFile >> "CfgStorm_Presets" >> _base] call EFUNC(core,readClass);

private _effects = [];
private _changed = [];
private _groups = keys _preset select { (_preset get _x) isEqualType createHashMap };
{
    private _group = _preset get _x;
    private _effect = _x;
    private _presets = [];
    {
        private _name = _x;
        private _values = ["CfgStorm_EffectPresets", _name] call EFUNC(core,loadClass);
        if ( count _values isEqualTo 0 ) then { continue };
        private _mod = ["CfgStorm_EffectPresets", _values get "classname"] call _fnc_modParent;
        // added by script: the preset it was added from, which may be added itself
        private _from = _values;
        private _steps = 0;
        while { _mod isEqualTo "" && { "addedfrom" in _from } && { _steps < 20 } } do {
            _mod = ["CfgStorm_EffectPresets", _from get "addedfrom"] call _fnc_modParent;
            _from = ["CfgStorm_EffectPresets", _from get "addedfrom"] call EFUNC(core,loadClass);
            _steps = _steps + 1;
        };
        // already used by another preset of this effect
        if ( _presets findIf { _x == _mod } > -1 ) then { _mod = "" };
        private _modValues = if ( _mod isEqualTo "" ) then { createHashMap } else { [configFile >> "CfgStorm_EffectPresets" >> _mod] call EFUNC(core,readClass) };
        if ( _mod isEqualTo "" ) then {
            // the nearest unused preset of a mod of the same effect
            private _best = 1e9;
            {
                private _candidate = [_x] call EFUNC(core,readClass);
                private _distance = [_effect, _values, _candidate] call _fnc_distance;
                if ( _distance < _best ) then { _best = _distance; _mod = configName _x; _modValues = _candidate };
            } forEach (("getNumber (_x >> 'scope') isEqualTo 2" configClasses (configFile >> "CfgStorm_EffectPresets"))
                select { getText (_x >> "effect") == _effect && { private _name = configName _x; _presets findIf { _x == _name } isEqualTo -1 } });
        };
        if ( _mod isEqualTo "" ) then { continue };
        _presets pushBack _mod;
        private _differences = ([_effect, _values, _modValues] call _fnc_differences) select { (_x select 0) in _modValues };
        _differences sort true;
        if ( _differences isNotEqualTo [] ) then { _changed pushBack [_mod, _differences] };
    } forEach ([_group get "presets"] param [0, [], [[]]]);

    private _coef = [_group get "coef"] param [0, 1, [0]];
    private _baseGroup = _baseValues getOrDefault [_effect, createHashMap];
    private _basePresets = ([_baseGroup getOrDefault ["presets", []]] param [0, [], [[]]]) apply { toLowerANSI _x };
    private _hasValues = _presets findIf { private _p = _x; _changed findIf { (_x select 0) == _p } > -1 } > -1;
    if ( _hasValues || { (_presets apply { toLowerANSI _x }) isNotEqualTo _basePresets } || { _coef isNotEqualTo (_baseGroup getOrDefault ["coef", 1]) } ) then {
        _effects pushBack [_effect, _presets, _coef];
    };
} forEach _groups;
// effects of the base storm that the storm doesn't have
{
    if ( (_baseValues get _x) isEqualType createHashMap && { !(_x in _groups) } ) then { _effects pushBack [_x, [], 1] };
} forEach keys _baseValues;
_effects sort true;
_changed sort true;

private _name = _preset getOrDefault ["displayname", ""];
if ( _name isEqualTo "" ) then { _name = _storm };
private _text = str [LIBRARY_VERSION, _name, _base, _effects, _changed, ""];
if ( _copy && isServer ) then {
    // without it, umlauts arrive as other characters
    forceUnicode 1;
    copyToClipboard _text;
    systemChat format [LLSTRING(editor_exportPreset_copied), _storm];
};
_text
