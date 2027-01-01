#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Config text for description.ext, from entries of the library. See "Config export" in extras\design\DESIGN.md.
*
* Notes:
* - Only changed values are written, everything else is inherited from the presets of the mod.
* - The storm inherits from its base storm. An effect is only written if its presets or coef differ from the base storm.
* - Class names: prefix, the name of the storm reduced to letters, numbers and _, and for an effect preset the name of the preset it
*   comes from, without "storm_".
* - Each class is imported once, also with several storms: a second import of the same class gives a warning.
*
* Arguments:
* 0: Entries, as from storm_dev_fnc_editor_toEntry <ARRAY>
* 1: Prefix of the class names <STRING> (default: "custom_")
*
* Return Value:
* Config text <STRING>
*
* Example:
* [[[] call storm_dev_fnc_editor_toEntry]] call storm_dev_fnc_editor_exportConfig
*
* Public: No
*/

params [ ["_entries", [], [[]]], ["_prefix", "custom_", [""]] ];

private _nl = toString [10];
private _fnc_value = {
    params ["_value"];
    switch ( true ) do {
        case ( _value isEqualType "" ): { str _value };
        case ( _value isEqualType [] ): { format ["{%1}", (_value apply { [_x] call _fnc_value }) joinString ", "] };
        case ( _value isEqualType true ): { str parseNumber _value };
        default { str _value };
    }
};

private _imports = [[], []];
// class names already written, in lower case: config isn't case-sensitive
private _taken = [];
private _presetClasses = [];
private _stormClasses = [];

{
    _x params ["", "_name", "_base", "_effects", "_valueList"];
    private _storm = _prefix + (_name regexReplace ["[^A-Za-z0-9_]", ""]);
    if ( _storm isEqualTo _prefix ) then { _storm = _prefix + "Storm" };
    // "my storm" and "myStorm" give the same class, and so do names without latin letters
    private _free = _storm;
    private _number = 2;
    while { toLowerANSI _free in _taken } do { _free = format ["%1_%2", _storm, _number]; _number = _number + 1 };
    _storm = _free;
    _taken pushBack toLowerANSI _storm;

    // effect presets with changed values
    private _renamed = createHashMap;
    {
        _x params ["_preset", "_pairs"];
        private _class = ["CfgStorm_EffectPresets", _preset] call EFUNC(core,loadClass);
        private _effect = _class getOrDefault ["effect", ""];
        private _short = (_class getOrDefault ["classname", _preset]) regexReplace ["^storm_/i", ""];
        private _newName = format ["%1_%2", _storm, _short];
        _renamed set [toLowerANSI _preset, _newName];
        (_imports select 0) pushBackUnique (_class getOrDefault ["classname", _preset]);

        private _lines = _pairs apply {
            _x params ["_entry", "_value"];
            // the entry as written in the definition
            private _definition = configFile >> "CfgStorm_Effects" >> _effect >> "entries" >> _entry;
            private _key = [_entry, configName _definition] select (isClass _definition);
            format ["        %1%2 = %3;", _key, ["", "[]"] select (_value isEqualType []), [_value] call _fnc_value]
        };
        _presetClasses pushBack format ["    class %1: %2 {%3%4%3    };", _newName, _class getOrDefault ["classname", _preset], _nl, _lines joinString _nl];
    } forEach _valueList;

    // the storm
    (_imports select 1) pushBackUnique _base;
    private _baseClass = ["CfgStorm_Presets", _base] call EFUNC(core,loadClass);
    private _lines = [format ["        displayName = %1;", str _name]];
    {
        _x params ["_effect", "_presets", "_coef"];
        private _names = _presets apply { str (_renamed getOrDefault [toLowerANSI _x, _x]) };
        // a class of the base storm is inherited, a new one isn't
        private _parent = ["", ": " + _effect] select ((_baseClass getOrDefault [toLowerANSI _effect, 0]) isEqualType createHashMap);
        _lines pushBack format ["        class %1%2 { presets[] = {%3}; coef = %4; };", _effect, _parent, _names joinString ", ", _coef];
    } forEach _effects;
    _stormClasses pushBack format ["    class %1: %2 {%3%4%3    };", _storm, _base, _nl, _lines joinString _nl];
} forEach _entries;

private _text = [];
if ( _presetClasses isNotEqualTo [] ) then {
    _text pushBack "class CfgStorm_EffectPresets {";
    _text append ((_imports select 0) apply { format ["    import %1 from CfgStorm_EffectPresets;", _x] });
    _text pushBack "";
    _text pushBack (_presetClasses joinString (_nl + _nl));
    _text pushBack "};";
    _text pushBack "";
};
_text pushBack "class CfgStorm_Presets {";
_text append ((_imports select 1) apply { format ["    import %1 from CfgStorm_Presets;", _x] });
_text pushBack "";
_text pushBack (_stormClasses joinString (_nl + _nl));
_text pushBack "};";

_text joinString _nl
