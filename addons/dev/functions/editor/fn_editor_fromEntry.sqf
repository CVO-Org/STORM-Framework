#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Loads an entry of the library, or an imported editor text, into the dialog. Checks everything, because the text may come from
* another version of STORM or from another person.
*
* Notes:
* - An entry of another format version isn't loaded: no migration while STORM is in alpha and beta.
* - What no longer fits is left out with a message: effects that aren't loaded, unknown presets, values that don't fit their
*   definition. The rest is loaded.
*
* Arguments:
* 0: Entry, as from storm_dev_fnc_editor_toEntry <ARRAY>
* 1: Only check, don't load <BOOL> (default: false)
*
* Return Value:
* 0: Entry can be loaded <BOOL>
* 1: Messages, in the language of this machine <ARRAY>
* 2: The entry with only what fits, to be stored instead of the one given. Empty if it can't be loaded <ARRAY>
*
* Example:
* [_entry] call storm_dev_fnc_editor_fromEntry
*
* Public: No
*/

params [ ["_entry", [], [[]]], ["_checkOnly", false, [false]] ];

// "nil" or "any" in a pasted text gives an element without a value
private _fnc_hasNil = {
    params ["_array"];
    (_array findIf { isNil "_x" || { _x isEqualType [] && { [_x] call _fnc_hasNil } } }) isNotEqualTo -1
};
if ( [_entry] call _fnc_hasNil ) exitWith { [false, [LLSTRING(editor_load_broken)], []] };

if ( count _entry < 6 || { (_entry select 0) isNotEqualTo LIBRARY_VERSION } ) exitWith {
    [false, [format [LLSTRING(editor_load_version), _entry param [0, "?"], LIBRARY_VERSION]], []]
};
// checked by hand: params would log an error for every wrong type of a pasted text
_entry params ["", "_name", "_base", "_effectList", "_valueList", "_saved"];
if !( _name isEqualType "" && { _base isEqualType "" } && { _effectList isEqualType [] } && { _valueList isEqualType [] } ) exitWith {
    [false, [LLSTRING(editor_load_broken)], []]
};
if !( _saved isEqualType "" ) then { _saved = "" };

if ( _base isEqualTo "" || { _base regexMatch "storm_dev_editor_.*/i" } || { count (["CfgStorm_Presets", _base] call EFUNC(core,getPreset)) isEqualTo 0 } ) exitWith {
    [false, [format [LLSTRING(editor_load_base), _base]], []]
};
_base = (["CfgStorm_Presets", _base] call EFUNC(core,loadClass)) get "classname";

private _messages = [];
private _effects = [_base] call FUNC(editor_baseEffects);
private _cleanEffects = [];
{
    if !( _x isEqualType [] && { count _x isEqualTo 3 } && { (_x select 0) isEqualType "" } && { (_x select 1) isEqualType [] } && { (_x select 2) isEqualType 0 } ) then {
        _messages pushBack LLSTRING(editor_load_broken);
        continue
    };
    _x params ["_effect", "_presets", "_coef"];
    private _key = (keys _effects) select { _x == _effect } param [0, ""];
    if ( _key isEqualTo "" ) then { _messages pushBack format [LLSTRING(editor_load_effect), _effect]; continue };

    private _known = [_key] call FUNC(editor_effectPresets);
    private _fitting = [];
    {
        private _preset = _x;
        private _found = if ( _preset isEqualType "" ) then { _known select { _x == _preset } } else { [] };
        if ( _found isEqualTo [] ) then { _messages pushBack format [LLSTRING(editor_load_preset), _preset, _effect] } else { _fitting pushBack (_found select 0) };
    } forEach _presets;
    // an exclusive effect takes one preset, as in the dialog
    if ( count _fitting > 1 && { ((["CfgStorm_Effects", _key] call EFUNC(core,loadClass)) getOrDefault ["slot", ""]) isNotEqualTo "" } ) then {
        _fitting resize 1;
        _messages pushBack format [LLSTRING(editor_load_exclusive), _effect, _fitting select 0];
    };
    if ( !finite _coef || { _coef < 0 } || { _coef > COEF_MAX } ) then {
        _messages pushBack format [LLSTRING(editor_load_coef), _effect, _coef];
        _coef = (_effects get _key) get "coef";
    };
    _effects set [_key, createHashMapFromArray [["presets", _fitting], ["coef", _coef]]];
    _cleanEffects pushBack [_key, _fitting, _coef];
} forEach _effectList;

private _values = createHashMap;
private _cleanValues = [];
{
    if !( _x isEqualType [] && { count _x isEqualTo 2 } && { (_x select 0) isEqualType "" } && { (_x select 1) isEqualType [] } ) then {
        _messages pushBack LLSTRING(editor_load_broken);
        continue
    };
    _x params ["_preset", "_pairs"];
    private _class = if ( _preset regexMatch "storm_dev_editor_.*/i" ) then { createHashMap } else { ["CfgStorm_EffectPresets", _preset] call EFUNC(core,loadClass) };
    if ( count _class isEqualTo 0 ) then { _messages pushBack format [LLSTRING(editor_load_preset), _preset, "?"]; continue };
    private _effect = _class get "effect";
    private _changes = createHashMap;
    {
        if !( _x isEqualType [] && { count _x isEqualTo 2 } && { (_x select 0) isEqualType "" } ) then {
            _messages pushBack LLSTRING(editor_load_broken);
            continue
        };
        _x params ["_entryName", "_value"];
        // only entries of the preset itself, as in storm_core_fnc_addEffectPreset
        private _problem = if ( toLowerANSI _entryName in _class ) then { [_effect, _entryName, _value] call EFUNC(core,checkEntry) } else { format ["'%1' has no such entry", _class get "classname"] };
        if ( _problem isEqualTo "" ) then { _changes set [toLowerANSI _entryName, _value] } else { _messages pushBack format [LLSTRING(editor_load_value), _preset, _entryName, _problem] };
    } forEach _pairs;
    if ( count _changes > 0 ) then {
        _values set [toLowerANSI (_class get "classname"), _changes];
        private _pairs = keys _changes apply { [_x, _changes get _x] };
        _pairs sort true;
        _cleanValues pushBack [_class get "classname", _pairs];
    };
} forEach _valueList;

private _clean = [LIBRARY_VERSION, _name, _base, _cleanEffects, _cleanValues, _saved];
if ( _checkOnly ) exitWith { [true, _messages, _clean] };

private _settings = uiNamespace getVariable [EDITOR_SETTINGS, createHashMap];
_settings set ["name", _name];
_settings set ["base", _base];
_settings set ["effects", _effects];
_settings set ["values", _values];
_settings set ["active", createHashMap];

[true, _messages, _clean]
