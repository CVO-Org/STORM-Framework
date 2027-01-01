#include "..\..\script_component.hpp"

// ctrlType
#define CT_EDIT 2
#define CT_COMBO 4
#define CT_XSLIDER 43
#define CT_CHECKBOX 77

/*
* Author: Zorn
* Shows the value of a row in the effects area: the text next to the control, a blue name if it is changed, and the reset button.
*
* Arguments:
* 0: Control that holds the value <CONTROL>
* 1: Also put the value into the control, after a value that didn't fit or a reset <BOOL> (default: false)
*
* Return Value:
* None
*
* Example:
* [_slider] call storm_dev_fnc_editor_showValue
*
* Public: No
*/

params [ ["_input", controlNull, [controlNull]], ["_restore", false, [false]] ];

(_input getVariable [QGVAR(editor_row), []]) params ["_presetName", "_entry", "_definition", "_label", "_text", "_reset"];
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

if ( !_restore ) exitWith {};

// setting a control raises its event
private _loading = isNil QGVAR(editor_loading);
if ( _loading ) then { GVAR(editor_loading) = true };
switch ( ctrlType _input ) do {
    case CT_EDIT: { _input ctrlSetText ([str _value, _value] select (_value isEqualType "")) };
    case CT_XSLIDER: { _input sliderSetPosition ([_definition, [_definition get "min", _value] select (_value isEqualType 0), true] call FUNC(editor_sliderValue)) };
    case CT_CHECKBOX: { _input cbSetChecked (_value isEqualTo 1) };
    case CT_COMBO: {
        for "_i" from 0 to (lbSize _input - 1) do {
            if ( _value isEqualType "" && { (_input lbData _i) == _value } ) exitWith { _input lbSetCurSel _i };
        };
    };
};
if ( _loading ) then { GVAR(editor_loading) = nil };
