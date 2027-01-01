#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Fills the list of effects: name, coef, number of presets and of changed values. Keeps the chosen effect.
*
* Arguments:
* 0: Dialog <DISPLAY>
*
* Return Value:
* None
*
* Example:
* [_display] call storm_dev_fnc_editor_fillEffects
*
* Public: No
*/

params [ ["_display", displayNull, [displayNull]] ];

if ( isNull _display ) exitWith {};

private _settings = uiNamespace getVariable [EDITOR_SETTINGS, createHashMap];
private _effects = _settings getOrDefault ["effects", createHashMap];
private _values = _settings getOrDefault ["values", createHashMap];
private _chosen = _settings getOrDefault ["effect", ""];

private _list = _display displayCtrl IDC_EDITOR_EFFECTS;
private _loading = isNil QGVAR(editor_loading);
if ( _loading ) then { GVAR(editor_loading) = true };
lbClear _list;

private _names = keys _effects;
_names sort true;
{
    private _group = _effects get _x;
    private _presets = _group get "presets";
    private _changed = 0;
    { _changed = _changed + count (_values getOrDefault [toLowerANSI _x, createHashMap]) } forEach _presets;

    private _index = _list lbAdd format ["%1  x%2", [_x] call FUNC(editor_effectName), (_group get "coef") toFixed 2];
    _list lbSetData [_index, _x];
    _list lbSetTextRight [_index, if ( _changed > 0 ) then { format ["%1 / %2*", count _presets, _changed] } else { str count _presets }];
    _list lbSetTooltip [_index, format [LLSTRING(editor_effect_tooltip), count _presets, _changed]];
    // effects that the storm doesn't use are grey
    if ( _presets isEqualTo [] ) then { _list lbSetColor [_index, [0.6, 0.6, 0.6, 1]] };
    if ( _x == _chosen ) then { _list lbSetCurSel _index };
} forEach _names;

if ( _loading ) then { GVAR(editor_loading) = nil };
