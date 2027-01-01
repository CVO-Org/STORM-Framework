#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The presets or the coef of the chosen effect have changed in the dialog.
*
* Arguments:
* 0: What: "preset" (exclusive: the one preset), "select" (stackable: show this one), "add", "remove" (the shown one) or "coef" <STRING>
* 1: Preset, or the coef <STRING or NUMBER>
*
* Return Value:
* None
*
* Example:
* ["add", "storm_fx_particle_Snow"] call storm_dev_fnc_editor_changePresets
*
* Public: No
*/

params [ ["_action", "", [""]], ["_value", ""] ];

if ( !isNil QGVAR(editor_loading) ) exitWith {};

private _display = findDisplay IDD_EDITOR;
private _settings = uiNamespace getVariable [EDITOR_SETTINGS, createHashMap];
private _effect = _settings getOrDefault ["effect", ""];
private _group = (_settings getOrDefault ["effects", createHashMap]) getOrDefault [_effect, createHashMap];
if ( count _group isEqualTo 0 ) exitWith {};
private _active = _settings getOrDefault ["active", createHashMap, true];
private _presets = _group get "presets";

switch ( _action ) do {
    case "preset": { _group set ["presets", [[_value], []] select (_value isEqualTo "")] };
    case "select": { _active set [_effect, _value] };
    case "add": {
        if ( _value isEqualTo "" || { _value in _presets } ) exitWith {};
        // one per type of an effect with types, like blur of postProcessing
        private _type = [_effect, _value] call FUNC(editor_presetType);
        if ( _type isNotEqualTo "" ) then { _presets = _presets select { ([_effect, _x] call FUNC(editor_presetType)) isNotEqualTo _type } };
        _group set ["presets", _presets + [_value]];
        _active set [_effect, _value];
    };
    case "remove": {
        _group set ["presets", _presets - [_active getOrDefault [_effect, ""]]];
        _active deleteAt _effect;
    };
    case "coef": {
        _group set ["coef", _value];
        (_display displayCtrl IDC_EDITOR_COEF_TEXT) ctrlSetText (_value toFixed 2);
    };
};

[_display] call FUNC(editor_fillEffects);
// a moving slider keeps its rows
if ( _action isNotEqualTo "coef" ) then { [_display] call FUNC(editor_showEffect) };
["effects", ""] call FUNC(editor_changed);
