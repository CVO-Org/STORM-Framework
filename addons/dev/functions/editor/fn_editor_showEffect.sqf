#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Shows the chosen effect: its presets, coef, and one row per value of the chosen preset. The rows are built from the definitions in
* CfgStorm_Effects >> <effect> >> entries, so an effect of another mod gets its controls without code here.
*
* Notes:
* - number: slider. bool: checkbox. enum: list. string, array, color, an enum that holds a number, and a number without limits: text
*   field.
* - A row shows the value with the changes of the editor, a changed one has a blue name and a button that resets it. The tooltip has
*   the limits and the value of the preset.
*
* Arguments:
* 0: Dialog <DISPLAY>
*
* Return Value:
* None
*
* Example:
* [_display] call storm_dev_fnc_editor_showEffect
*
* Public: No
*/

params [ ["_display", displayNull, [displayNull]] ];

if ( isNull _display ) exitWith {};

private _settings = uiNamespace getVariable [EDITOR_SETTINGS, createHashMap];
private _effects = _settings getOrDefault ["effects", createHashMap];
private _effect = _settings getOrDefault ["effect", ""];
if !( _effect in _effects ) then {
    private _names = keys _effects;
    _names sort true;
    _effect = _names param [0, ""];
    _settings set ["effect", _effect];
};
if ( _effect isEqualTo "" ) exitWith {};
// the library is shown. The effect is built again when its tab comes back
if ( (_settings getOrDefault ["tab", "effects"]) isNotEqualTo "effects" ) exitWith {};

private _loading = isNil QGVAR(editor_loading);
if ( _loading ) then { GVAR(editor_loading) = true };

private _definition = ["CfgStorm_Effects", _effect] call EFUNC(core,loadClass);
private _exclusive = (_definition getOrDefault ["slot", ""]) isNotEqualTo "";
private _group = _effects get _effect;
private _presets = _group get "presets";
private _all = [_effect] call FUNC(editor_effectPresets);

(_display displayCtrl IDC_EDITOR_EFFECT_TITLE) ctrlSetText format ["%1 - %2", [_effect] call FUNC(editor_effectName), [LLSTRING(editor_stackable), LLSTRING(editor_exclusive)] select _exclusive];

// --- presets
{ (_display displayCtrl _x) ctrlShow _exclusive } forEach [IDC_EDITOR_PRESET];
{ (_display displayCtrl _x) ctrlShow !_exclusive } forEach [IDC_EDITOR_PRESET_LIST, IDC_EDITOR_PRESET_ADD, IDC_EDITOR_PRESET_REMOVE];

private _active = "";
if ( _exclusive ) then {
    private _combo = _display displayCtrl IDC_EDITOR_PRESET;
    lbClear _combo;
    _combo lbSetData [_combo lbAdd LLSTRING(editor_none), ""];
    {
        private _index = _combo lbAdd _x;
        _combo lbSetData [_index, _x];
    } forEach _all;
    _active = _presets param [0, ""];
    _combo lbSetCurSel ((_all find _active) + 1);
} else {
    private _activeList = _settings getOrDefault ["active", createHashMap];
    _active = _activeList getOrDefault [_effect, ""];
    if !( _active in _presets ) then { _active = _presets param [0, ""] };

    private _list = _display displayCtrl IDC_EDITOR_PRESET_LIST;
    lbClear _list;
    {
        private _index = _list lbAdd _x;
        _list lbSetData [_index, _x];
        if ( _x == _active ) then { _list lbSetCurSel _index };
    } forEach _presets;

    private _add = _display displayCtrl IDC_EDITOR_PRESET_ADD;
    lbClear _add;
    _add lbSetData [_add lbAdd LLSTRING(editor_add), ""];
    {
        private _index = _add lbAdd _x;
        _add lbSetData [_index, _x];
    } forEach (_all - _presets);
    _add lbSetCurSel 0;
};
(_settings getOrDefault ["active", createHashMap, true]) set [_effect, _active];

// --- coef
(_display displayCtrl IDC_EDITOR_COEF) sliderSetPosition (_group get "coef");
(_display displayCtrl IDC_EDITOR_COEF_TEXT) ctrlSetText ((_group get "coef") toFixed 2);

// --- values of the chosen preset
private _box = _display displayCtrl IDC_EDITOR_VALUES;
{ ctrlDelete _x } forEach ((allControls _display) select { ctrlParentControlsGroup _x isEqualTo _box });

(_display displayCtrl IDC_EDITOR_RESET_ALL) ctrlShow (_active isNotEqualTo "");
(_display displayCtrl IDC_EDITOR_VALUES_TITLE) ctrlSetText ([LLSTRING(editor_noPreset), format [LLSTRING(editor_values), _active]] select (_active isNotEqualTo ""));

if ( _active isEqualTo "" ) exitWith { if ( _loading ) then { GVAR(editor_loading) = nil } };

private _preset = ["CfgStorm_EffectPresets", _active] call EFUNC(core,loadClass);
private _changes = (_settings getOrDefault ["values", createHashMap]) getOrDefault [toLowerANSI _active, createHashMap];
private _entries = _definition getOrDefault ["entries", createHashMap];

private _row = 0;
{
    private _entry = toLowerANSI configName _x;
    private _def = _entries getOrDefault [_entry, createHashMap];
    if ( (_def getOrDefault ["fixed", 0]) isEqualTo 1 || { !(_entry in _preset) } ) then { continue };

    private _value = _changes getOrDefault [_entry, _preset get _entry];
    private _type = _def getOrDefault ["type", ""];
    private _top = EDITOR_H(_row * ROW_H);

    private _hasLimits = "min" in _def && { "max" in _def };
    private _unit = _def getOrDefault ["unit", ""];
    private _original = _preset get _entry;
    private _lines = [_def getOrDefault ["tooltip", ""]];
    if ( _hasLimits ) then { _lines pushBack trim format [LLSTRING(editor_row_limits), _def get "min", _def get "max", _unit] };
    _lines pushBack format [LLSTRING(editor_row_preset), [_original, "-"] select (_original isEqualTo "")];
    _lines pushBack configName _x;
    private _tooltip = _lines joinString toString [10];

    private _label = _display ctrlCreate ["RscText", -1, _box];
    _label ctrlSetPosition [0, _top, EDITOR_W(6.6), EDITOR_H(1)];
    _label ctrlSetText (_def getOrDefault ["displayname", configName _x]);
    _label ctrlSetTooltip _tooltip;
    _label ctrlCommit 0;

    private _text = _display ctrlCreate ["RscText", -1, _box];
    _text ctrlSetPosition [EDITOR_W(14.4), _top, EDITOR_W(3), EDITOR_H(1)];
    _text ctrlCommit 0;

    private _reset = _display ctrlCreate ["RscButtonMenu", -1, _box];
    _reset ctrlSetPosition [EDITOR_W(17.5), _top, EDITOR_W(1.4), EDITOR_H(1)];
    _reset ctrlSetText "×";
    _reset ctrlSetTooltip LLSTRING(editor_reset_desc);
    _reset ctrlCommit 0;

    // the control that holds the value
    private _input = switch ( true ) do {
        case ( _type isEqualTo "number" && _hasLimits ): {
            private _slider = _display ctrlCreate ["RscXSliderH", -1, _box];
            private _step = _def getOrDefault ["step", 0.01];
            if ( (_def getOrDefault ["scale", ""]) == "log" ) then {
                _slider sliderSetRange [0, 1];
                _slider sliderSetSpeed [0.01, 0.1];
            } else {
                _slider sliderSetRange [_def get "min", _def get "max"];
                _slider sliderSetSpeed [_step, _step * 10];
            };
            _slider sliderSetPosition ([_def, [_def get "min", _value] select (_value isEqualType 0), true] call FUNC(editor_sliderValue));
            _slider ctrlAddEventHandler ["SliderPosChanged", {
                params ["_control", "_position"];
                [_control, [_control getVariable QGVAR(editor_definition), _position] call FUNC(editor_sliderValue)] call FUNC(editor_setValue);
            }];
            _slider setVariable [QGVAR(editor_definition), _def];
            _slider
        };
        case ( _type isEqualTo "bool" ): {
            private _box2 = _display ctrlCreate ["RscCheckBox", -1, _box];
            _box2 cbSetChecked (_value isEqualTo 1);
            _box2 ctrlAddEventHandler ["CheckedChanged", { params ["_control", "_checked"]; [_control, _checked] call FUNC(editor_setValue) }];
            _box2
        };
        case ( _type isEqualTo "enum" && { _value isEqualType "" } ): {
            private _combo = _display ctrlCreate ["RscCombo", -1, _box];
            {
                private _index = _combo lbAdd _x;
                _combo lbSetData [_index, _x];
                if ( _x == _value ) then { _combo lbSetCurSel _index };
            } forEach (_def getOrDefault ["values", []]);
            _combo ctrlAddEventHandler ["LBSelChanged", { params ["_control", "_index"]; [_control, _control lbData _index] call FUNC(editor_setValue) }];
            _combo
        };
        default {
            private _edit = _display ctrlCreate ["RscEdit", -1, _box];
            _edit ctrlSetText ([str _value, _value] select (_value isEqualType ""));
            _edit ctrlSetBackgroundColor [0, 0, 0, 0.5];
            _edit ctrlAddEventHandler ["KillFocus", {
                params ["_control"];
                private _text = trim ctrlText _control;
                private _value = switch ( true ) do {
                    case ( (_control getVariable QGVAR(editor_type)) isEqualTo "string" ): { _text };
                    // text that isn't an array stays text, then the check names the wrong type
                    case ( _text select [0, 1] isEqualTo "[" ): {
                        private _array = parseSimpleArray _text;
                        [_text, _array] select (_array isNotEqualTo [] || { _text regexMatch "\[\s*\]" })
                    };
                    case ( _text isEqualTo "" ): { "" };
                    case ( _text regexMatch "[+-]?[0-9]+(\.[0-9]*)?" ): { parseNumber _text };
                    default { _text };
                };
                [_control, _value] call FUNC(editor_setValue);
            }];
            _edit setVariable [QGVAR(editor_type), _type];
            _edit
        };
    };
    _input ctrlSetPosition [EDITOR_W(6.7), _top, EDITOR_W(7.6), EDITOR_H(1)];
    _input ctrlSetTooltip _tooltip;
    _input ctrlCommit 0;

    _input setVariable [QGVAR(editor_row), [_active, _entry, _def, _label, _text, _reset]];
    _reset ctrlAddEventHandler ["ButtonClick", { [_this select 0] call FUNC(editor_resetRow) }];
    _reset setVariable [QGVAR(editor_input), _input];

    [_input] call FUNC(editor_showValue);
    _row = _row + 1;
} forEach ("true" configClasses (configFile >> "CfgStorm_Effects" >> _effect >> "entries"));

if ( _loading ) then { GVAR(editor_loading) = nil };
