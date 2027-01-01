#include "..\script_component.hpp"

/*
* Author: Zorn
* Checks the properties of a storm or a modifier and returns those that can be used. Everything else is skipped with a log line:
* - properties that no loaded effect knows, and values of the wrong type
* - effect presets that are unknown, a base class or belong to another effect
* - a coefficient that isn't a number from 0 to 1.5
* - entries that don't fit their definition, see storm_core_fnc_checkEntry
*
* Notes:
* - What isn't a property of an effect is left out without a log line: scope, displayName, description and modifiers.
* - Base classes of other mods can have empty properties for effects that aren't loaded, that isn't worth a log line either.
*
* Arguments:
* 0: Storm or modifier, as from storm_core_fnc_loadClass or from a script <HASHMAP>
* 1: What it is, for the log <STRING>
*
* Return Value:
* The same properties. Keys are lower case and effect presets are written as in the config <HASHMAP>
*
* Example:
* [createHashMapFromArray [["fog_viewDistance", 60]], "My storm"] call storm_core_fnc_checkStorm
*
* Public: No
*/

params ["_values", "_label"];

// name of the effect preset as in the config, "" if it can't be used
private _fnc_preset = {
    params ["_preset", "_effectName", "_key"];

    // logs the reason itself
    private _resolved = if ( _preset isEqualType "" ) then { [_preset] call FUNC(resolveEffectPreset) } else { [] };
    if ( _resolved isEqualTo [] ) exitWith {
        WARNING_3("%1: effect preset '%2' of '%3' is skipped",_label,_preset,_key);
        ""
    };
    if ( (_resolved select 0) != _effectName ) exitWith {
        WARNING_4("%1: effect preset '%2' is skipped because it belongs to effect '%3' and not to '%4'",_label,_preset,_resolved select 0,_key);
        ""
    };
    _resolved select 2
};

// one level: a storm with its properties, or the class of an effect with its types
private _fnc_check = {
    params ["_values", "_level", "_isStorm"];

    private _result = createHashMap;
    {
        if ( isNil "_y" || { !(_x isEqualType "") } ) then {
            WARNING_2("%1: '%2' is skipped because it has no value or isn't a text",_label,_x);
            continue
        };

        private _key = toLowerANSI _x;
        private _value = _y;
        if ( _isStorm && { _key in STORM_META } ) then { continue };

        // the longest one that fits: the name of a property can start like another one
        private _name = "";
        {
            if ( count _x > count _name && { _key isEqualTo _x || { (_key find (_x + "_")) isEqualTo 0 } } ) then { _name = _x };
        } forEach keys _level;

        if ( _name isEqualTo "" ) then {
            if !( _value in ["", []] ) then { WARNING_2("%1: property '%2' is skipped because no loaded effect knows it",_label,_key) };
            continue
        };

        private _effect = ["CfgStorm_Effects", _level get _name] call FUNC(loadClass);
        private _effectName = _effect get "classname";
        private _types = if ( _isStorm ) then { _effect getOrDefault ["types", []] } else { [] };
        private _isList = _isStorm && { (_effect getOrDefault ["stackable", 0]) isEqualTo 1 };
        private _entry = _key select [count _name + 1];

        private _problem = switch ( true ) do {
            case ( _entry isEqualTo "coef" ): {
                ["it has to be a number from 0 to 1.5", ""] select (_value isEqualType 0 && { finite _value } && { _value >= 0 } && { _value <= COEF_MAX })
            };
            case ( _entry isNotEqualTo "" && { _isList || { _types isNotEqualTo [] } } ): { "only the entries of a single effect preset can be changed" };
            case ( _entry isNotEqualTo "" ): { [_effectName, _entry, _value] call FUNC(checkEntry) };
            case ( _types isNotEqualTo [] ): { ["it has to be a class", ""] select (_value isEqualType createHashMap) };
            case ( _isList ): { ["it has to be a list of effect presets", ""] select (_value isEqualType []) };
            default { ["it has to be the name of an effect preset", ""] select (_value isEqualType "") };
        };
        if ( _problem isNotEqualTo "" ) then {
            WARNING_3("%1: '%2' is skipped because %3",_label,_key,_problem);
            continue
        };

        if ( _entry isEqualTo "" ) then {
            if ( _types isNotEqualTo [] ) exitWith {
                _value = [_value, createHashMapFromArray (_types apply { [toLowerANSI _x, _effectName] }), false] call _fnc_check;
            };

            // "" and {} take the effect out. If nothing of it can be used, there is no change, so a storm keeps its own under a modifier
            if ( _value in ["", []] ) exitWith {};
            if ( _isList ) then {
                _value = (_value apply { [_x, _effectName, _key] call _fnc_preset }) - [""];
            } else {
                _value = [_value, _effectName, _key] call _fnc_preset;
            };
            if ( _value in ["", []] ) then { continue };
        };

        _result set [_key, _value];
    } forEach _values;

    _result
};

[_values, [] call FUNC(getProperties), true] call _fnc_check
