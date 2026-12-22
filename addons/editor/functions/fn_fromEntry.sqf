#include "..\script_component.hpp"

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
* 0: Entry, as from storm_editor_fnc_toEntry <ARRAY>
* 1: Only check, don't load <BOOL> (default: false)
*
* Return Value:
* 0: Entry can be loaded <BOOL>
* 1: Messages, in the language of this machine <ARRAY>
*
* Example:
* [_entry] call storm_editor_fnc_fromEntry
*
* Public: No
*/

params [ ["_entry", [], [[]]], ["_checkOnly", false, [false]] ];

if ( count _entry < 6 || { (_entry select 0) isNotEqualTo LIBRARY_VERSION } ) exitWith {
    [false, [format [LLSTRING(load_version), _entry param [0, "?"], LIBRARY_VERSION]]]
};
_entry params [ "", ["_name", "", [""]], ["_base", "", [""]], ["_effectList", [], [[]]], ["_valueList", [], [[]]] ];

if ( count (["CfgStorm_Presets", _base] call EFUNC(core,getPreset)) isEqualTo 0 ) exitWith {
    [false, [format [LLSTRING(load_base), _base]]]
};

private _messages = [];
private _effects = [_base] call FUNC(baseEffects);
{
    _x params [ ["_effect", "", [""]], ["_presets", [], [[]]], ["_coef", 1, [0]] ];
    private _key = (keys _effects) select { _x == _effect } param [0, ""];
    if ( _key isEqualTo "" ) then { _messages pushBack format [LLSTRING(load_effect), _effect]; continue };

    private _known = [_key] call FUNC(effectPresets);
    private _fitting = [];
    {
        private _preset = _x;
        private _found = if ( _preset isEqualType "" ) then { _known select { _x == _preset } } else { [] };
        if ( _found isEqualTo [] ) then { _messages pushBack format [LLSTRING(load_preset), _preset, _effect] } else { _fitting pushBack (_found select 0) };
    } forEach _presets;
    if ( _coef < 0 || { _coef > COEF_MAX } ) then { _messages pushBack format [LLSTRING(load_coef), _effect, _coef]; _coef = 1 };
    _effects set [_key, createHashMapFromArray [["presets", _fitting], ["coef", _coef]]];
} forEach _effectList;

private _values = createHashMap;
{
    _x params [ ["_preset", "", [""]], ["_pairs", [], [[]]] ];
    private _class = ["CfgStorm_EffectPresets", _preset] call EFUNC(core,loadClass);
    if ( count _class isEqualTo 0 ) then { _messages pushBack format [LLSTRING(load_preset), _preset, "?"]; continue };
    private _effect = _class get "effect";
    private _changes = createHashMap;
    {
        _x params [ ["_entryName", "", [""]], "_value" ];
        private _problem = [_effect, _entryName, _value] call EFUNC(core,checkEntry);
        if ( _problem isEqualTo "" ) then { _changes set [toLowerANSI _entryName, _value] } else { _messages pushBack format [LLSTRING(load_value), _preset, _entryName, _problem] };
    } forEach _pairs;
    if ( count _changes > 0 ) then { _values set [toLowerANSI (_class get "classname"), _changes] };
} forEach _valueList;

if ( _checkOnly ) exitWith { [true, _messages] };

private _settings = uiNamespace getVariable [EDITOR_SETTINGS, createHashMap];
_settings set ["name", _name];
_settings set ["base", _base];
_settings set ["effects", _effects];
_settings set ["values", _values];
_settings set ["active", createHashMap];

[true, _messages]
