#include "..\script_component.hpp"

/*
* Author: Zorn
* Shows the value of a row in the effects area: the text next to the control, a blue name if it is changed, and the reset button.
*
* Arguments:
* 0: Control that holds the value <CONTROL>
* 1: Also put the value back into a text field, after a value that didn't fit <BOOL> (default: false)
*
* Return Value:
* None
*
* Example:
* [_slider] call storm_editor_fnc_showValue
*
* Public: No
*/

params [ ["_input", controlNull, [controlNull]], ["_restore", false, [false]] ];

(_input getVariable [QGVAR(row), []]) params ["_presetName", "_entry", "_definition", "_label", "_text", "_reset"];
if ( isNil "_presetName" ) exitWith {};

private _settings = uiNamespace getVariable [EDITOR_SETTINGS, createHashMap];
private _changes = (_settings getOrDefault ["values", createHashMap]) getOrDefault [toLowerANSI _presetName, createHashMap];
private _changed = _entry in _changes;
private _value = _changes getOrDefault [_entry, (["CfgStorm_EffectPresets", _presetName] call EFUNC(core,loadClass)) get _entry];

// a step of 0.01 shows two decimals
private _decimals = if ( (_definition getOrDefault ["type", ""]) isEqualTo "number" ) then {
    count (((str (_definition getOrDefault ["step", 1])) splitString ".") param [1, ""]) min 4
} else { 0 };
private _shown = switch ( true ) do {
    case ( _value isEqualTo "" ): { "-" };
    case ( _value isEqualType 0 ): { format ["%1 %2", _value toFixed _decimals, _definition getOrDefault ["unit", ""]] };
    case ( _value isEqualType "" ): { "" };
    default { "" };
};
_text ctrlSetText trim _shown;

_label ctrlSetTextColor ([[1, 1, 1, 1], [0.55, 0.74, 0.92, 1]] select _changed);
_reset ctrlShow _changed;

if ( _restore && { ctrlType _input isEqualTo 2 } ) then {
    _input ctrlSetText ([str _value, _value] select (_value isEqualType ""));
};
