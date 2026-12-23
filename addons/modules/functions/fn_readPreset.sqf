#include "..\script_component.hpp"

/*
* Author: Zorn
* Reads the effect preset of a preset module and checks the values. What can't be used is left out, with a text that says why.
* The attributes of the module class name the entries. Their types and limits are in CfgStorm_Effects >> <effect> >> entries.
*
* Arguments:
* 0: Module <OBJECT>
*
* Return Value:
* 0: Name <STRING>
* 1: Effect preset to start from <STRING>
* 2: Values to change: entry -> number <HASHMAP>
* 3: Texts about values that can't be used, in the language of this machine <ARRAY>
*
* Example:
* [_logic] call storm_modules_fnc_readPreset
*
* Public: No
*/

params ["_logic"];

private _config = configOf _logic;
private _effect = getText (_config >> QGVAR(effect));
private _values = createHashMap;
private _problems = [];

{
    private _entry = getText (_x >> QGVAR(entry));
    if ( _entry isEqualTo "" ) then { continue };

    private _text = trim ([_logic, configName _x, ""] call FUNC(readAttribute));
    if ( _text isEqualTo "" ) then { continue };

    // a comma is usual in some countries
    private _number = _text regexReplace [",", "."];
    if !( _number regexMatch "[+-]?([0-9]+\.?[0-9]*|\.[0-9]+)" ) then {
        _problems pushBack format [LLSTRING(problem_number), getText (_x >> "displayName"), _text];
        continue
    };

    _number = parseNumber _number;
    if ( ([_effect, _entry, _number] call EFUNC(core,checkEntry)) isNotEqualTo "" ) then {
        private _definition = ((["CfgStorm_Effects", _effect] call EFUNC(core,loadClass)) getOrDefault ["entries", createHashMap]) getOrDefault [toLowerANSI _entry, createHashMap];
        _problems pushBack format [LLSTRING(problem_range), getText (_x >> "displayName"), _text, _definition getOrDefault ["min", 0], _definition getOrDefault ["max", 1]];
        continue
    };

    _values set [_entry, _number];
} forEach ("true" configClasses (_config >> "Attributes"));

private _base = [_logic, "StartFrom", ""] call FUNC(readAttribute);
if ( _base isEqualTo "" ) then { _base = getText (_config >> QGVAR(base)) };

[trim ([_logic, "Name", ""] call FUNC(readAttribute)), _base, _values, _problems]
