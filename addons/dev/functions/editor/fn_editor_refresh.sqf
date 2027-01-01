#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Shows the settings in every control of the dialog, after they changed outside of it: a loaded entry of the library.
*
* Arguments:
* 0: Dialog <DISPLAY>
*
* Return Value:
* None
*
* Example:
* [_display] call storm_dev_fnc_editor_refresh
*
* Public: No
*/

params [ ["_display", displayNull, [displayNull]] ];

if ( isNull _display ) exitWith {};

private _settings = uiNamespace getVariable [EDITOR_SETTINGS, createHashMap];
private _loading = isNil QGVAR(editor_loading);
if ( _loading ) then { GVAR(editor_loading) = true };

private _combo = _display displayCtrl IDC_EDITOR_BASE;
for "_i" from 0 to (lbSize _combo - 1) do {
    if ( (_combo lbData _i) == (_settings getOrDefault ["base", ""]) ) exitWith { _combo lbSetCurSel _i };
};
(_display displayCtrl IDC_EDITOR_NAME) ctrlSetText (_settings getOrDefault ["name", ""]);
(_display displayCtrl IDC_EDITOR_INTENSITY) sliderSetPosition (_settings getOrDefault ["intensity", 0.75]);
(_display displayCtrl IDC_EDITOR_DURATION) ctrlSetText str (_settings getOrDefault ["duration", 60]);
(_display displayCtrl IDC_EDITOR_LIVE) cbSetChecked (_settings getOrDefault ["live", true]);

[_display] call FUNC(editor_fillEffects);
[_display, _settings getOrDefault ["tab", "effects"]] call FUNC(editor_showTab);
[_display, true] call FUNC(editor_showStatus);

if ( _loading ) then { GVAR(editor_loading) = nil };
