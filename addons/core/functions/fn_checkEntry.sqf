#include "..\script_component.hpp"

/*
* Author: Zorn
* Checks a value for an entry of an effect preset against the definition of the entry in CfgStorm_Effects >> <effect> >> entries.
* Used for every value that doesn't come from a config: modules, the preset editor and scripts.
*
* Notes:
* - An entry without a definition, or with fixed = 1, can't be changed.
* - Types: number, string, enum, bool, array, color, class. See "Types and limits of the values" in extras\design\DESIGN.md.
* - array: elementType is "number" (default, with min and max), "string" or "any".
* - allowEmpty = 1 also allows "" for every type.
*
* Arguments:
* 0: Effect, class in CfgStorm_Effects <STRING>
* 1: Entry of the effect preset, not case-sensitive <STRING>
* 2: Value <ANY>
* 3: Also check fixed entries, for the presets of the mods <BOOL> (default: false)
*
* Return Value:
* Empty if the value fits, otherwise the reason in English, for the log <STRING>
*
* Example:
* ["fog", "viewDistance", 200] call storm_core_fnc_checkEntry
*
* Public: Yes
*/

params [ ["_effect", "", [""]], ["_entry", "", [""]], "_value", ["_withFixed", false, [false]] ];

private _definition = ((["CfgStorm_Effects", _effect] call FUNC(loadClass)) getOrDefault ["entries", createHashMap]) getOrDefault [toLowerANSI _entry, createHashMap];
if ( count _definition isEqualTo 0 ) exitWith { format ["effect '%1' has no such entry", _effect] };
if ( !_withFixed && { (_definition getOrDefault ["fixed", 0]) isEqualTo 1 } ) exitWith { "it can't be changed" };
if ( isNil "_value" ) exitWith { "there is no value" };

if ( _value isEqualTo "" && { (_definition getOrDefault ["allowempty", 0]) isEqualTo 1 } ) exitWith { "" };

private _min = _definition getOrDefault ["min", -1e30];
private _max = _definition getOrDefault ["max", 1e30];
private _fnc_number = { _this isEqualType 0 && { finite _this } && { _this >= _min } && { _this <= _max } };
private _limits = format ["a number from %1 to %2", _min, _max];

switch ( _definition getOrDefault ["type", ""] ) do {
    case "number": {
        [format ["it has to be %1", _limits], ""] select (_value call _fnc_number)
    };
    case "string": {
        if !( _value isEqualType "" ) exitWith { "it has to be a text" };
        ["it can't be empty", ""] select (_value isNotEqualTo "")
    };
    case "enum": {
        // an enum with limits also takes a number, like the direction of a sound: "WIND", "RAND" or degrees
        private _values = (_definition getOrDefault ["values", []]) apply { toLowerANSI _x };
        private _fits = if ( _value isEqualType "" ) then { toLowerANSI _value in _values } else { "min" in _definition && { _value call _fnc_number } };
        [format ["it has to be one of %1%2", _definition getOrDefault ["values", []], [" or " + _limits, ""] select !("min" in _definition)], ""] select _fits
    };
    case "bool": {
        ["it has to be 0 or 1", ""] select (_value in [0, 1])
    };
    case "array": {
        if !( _value isEqualType [] ) exitWith { "it has to be an array" };
        private _count = _definition getOrDefault ["count", -1];
        if ( _count >= 0 && { count _value isNotEqualTo _count } ) exitWith { format ["it has to have %1 elements", _count] };
        private _elementType = _definition getOrDefault ["elementtype", "number"];
        if ( _elementType isEqualTo "any" ) exitWith { "" };
        if ( _elementType isEqualTo "string" ) exitWith {
            ["every element has to be a text", ""] select (_value findIf { !(_x isEqualType "") } isEqualTo -1)
        };
        [format ["every element has to be %1", _limits], ""] select (_value findIf { !(_x call _fnc_number) } isEqualTo -1)
    };
    case "color": {
        if !( _value isEqualType [] ) exitWith { "it has to be an array" };
        private _count = [3, 4] select ((_definition getOrDefault ["alpha", 0]) isEqualTo 1);
        if ( count _value isNotEqualTo _count ) exitWith { format ["it has to have %1 elements", _count] };
        ["every element has to be a number from 0 to 1", ""] select (_value findIf { !(_x isEqualType 0) || { !finite _x } || { _x < 0 } || { _x > 1 } } isEqualTo -1)
    };
    case "class": {
        ["it has to be a class", ""] select (_value isEqualType createHashMap)
    };
    default { format ["the definition has an unknown type '%1'", _definition getOrDefault ["type", ""]] };
}
