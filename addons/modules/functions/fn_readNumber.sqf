#include "..\script_component.hpp"

/*
* Author: Zorn
* Reads a number that someone typed in, for an entry of an effect preset. Its limits are in CfgStorm_Effects >> <effect> >> entries.
*
* Arguments:
* 0: Effect, as in CfgStorm_Effects <STRING>
* 1: Entry <STRING>
* 2: Name of the field, for the text about a problem <STRING>
* 3: Text from the field <STRING>
*
* Return Value:
* 0: Number, "" if the field is empty or can't be used <NUMBER|STRING>
* 1: What is wrong, in the language of this machine. Empty if nothing is <STRING>
*
* Example:
* ["fog", "viewDistance", "View distance (m)", "60"] call storm_modules_fnc_readNumber
*
* Public: No
*/

params ["_effect", "_entry", "_label", "_text"];

_text = trim _text;
if ( _text isEqualTo "" ) exitWith { ["", ""] };

// a comma is usual in some countries
private _number = _text regexReplace [",", "."];
if !( _number regexMatch "[+-]?([0-9]+\.?[0-9]*|\.[0-9]+)" ) exitWith { ["", format [LLSTRING(problem_number), _label, _text]] };

_number = parseNumber _number;
if ( ([_effect, _entry, _number] call EFUNC(core,checkEntry)) isNotEqualTo "" ) exitWith {
    private _definition = ((["CfgStorm_Effects", _effect] call EFUNC(core,loadClass)) getOrDefault ["entries", createHashMap]) getOrDefault [toLowerANSI _entry, createHashMap];
    ["", format [LLSTRING(problem_range), _label, _text, _definition getOrDefault ["min", 0], _definition getOrDefault ["max", 1]]]
};

[_number, ""]
