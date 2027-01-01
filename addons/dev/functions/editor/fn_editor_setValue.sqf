#include "..\..\script_component.hpp"

/*
* Author: Zorn
* A value in a row of the effects area has changed. Keeps it if it fits its definition and differs from the preset, otherwise
* shows the last value again.
*
* Arguments:
* 0: Control that holds the value <CONTROL>
* 1: Value, nil resets it to that of the preset <ANY>
*
* Return Value:
* Value was kept <BOOL>
*
* Example:
* [_slider, 0.4] call storm_dev_fnc_editor_setValue
*
* Public: No
*/

params [ ["_input", controlNull, [controlNull]], "_value" ];

if ( !isNil QGVAR(editor_loading) || { isNull _input } ) exitWith { false };

(_input getVariable [QGVAR(editor_row), []]) params ["_presetName", "_entry", "_definition"];
if ( isNil "_presetName" ) exitWith { false };

private _settings = uiNamespace getVariable [EDITOR_SETTINGS, createHashMap];
private _values = _settings getOrDefault ["values", createHashMap, true];
private _changes = _values getOrDefault [toLowerANSI _presetName, createHashMap, true];
private _original = (["CfgStorm_EffectPresets", _presetName] call EFUNC(core,loadClass)) get _entry;

private _kept = true;
if ( isNil "_value" || { _value isEqualTo _original } ) then {
    _changes deleteAt _entry;
} else {
    private _effect = (["CfgStorm_EffectPresets", _presetName] call EFUNC(core,loadClass)) getOrDefault ["effect", ""];
    private _problem = [_effect, _entry, _value] call EFUNC(core,checkEntry);
    if ( _problem isEqualTo "" ) then {
        _changes set [_entry, _value];
    } else {
        _kept = false;
        hint format [LLSTRING(editor_wrongValue), _definition getOrDefault ["displayname", _entry], _value];
    };
};
if ( count _changes isEqualTo 0 ) then { _values deleteAt toLowerANSI _presetName };

private _display = ctrlParent _input;
[_input, !_kept] call FUNC(editor_showValue);
[_display] call FUNC(editor_fillEffects);
["effects", ""] call FUNC(editor_changed);

_kept
