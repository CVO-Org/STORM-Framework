#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Fills the dialog from the settings and starts the status, which follows the running storm.
*
* Arguments:
* 0: Dialog <DISPLAY>
*
* Return Value:
* None
*
* Example:
* [_display] call storm_dev_fnc_editor_onLoad
*
* Public: No
*/

params ["_display"];

private _settings = uiNamespace getVariable [EDITOR_SETTINGS, createHashMap];

// filling the controls raises their events. Cleared in the next frame, in case the game raises them late
GVAR(editor_loading) = true;
[{ GVAR(editor_loading) = nil }] call CBA_fnc_execNextFrame;

// base storms: every usable storm of the mods, also those added while the editor runs
private _combo = _display displayCtrl IDC_EDITOR_BASE;
{
    _x params ["_class", "_displayName"];
    private _index = _combo lbAdd _displayName;
    _combo lbSetData [_index, _class];
    private _description = (["CfgStorm_Presets", _class] call EFUNC(core,loadClass)) getOrDefault ["description", ""];
    _combo lbSetTooltip [_index, ([_description, _class] - [""]) joinString toString [10]];
    if ( _class == (_settings getOrDefault ["base", ""]) ) then { _combo lbSetCurSel _index };
} forEach ((["CfgStorm_Presets"] call EFUNC(core,listPresets)) select { !((_x select 0) regexMatch "storm_dev_editor_.*/i") });
// the storm of the settings may be gone, for example after a mod was unloaded
if ( lbCurSel _combo isEqualTo -1 && { lbSize _combo > 0 } ) then {
    _combo lbSetCurSel 0;
    _settings set ["base", _combo lbData 0];
    _settings deleteAt "effects";
};

if !( "effects" in _settings ) then { _settings set ["effects", [_settings get "base"] call FUNC(editor_baseEffects)] };
[_display] call FUNC(editor_fillEffects);
[_display, _settings getOrDefault ["tab", "effects"]] call FUNC(editor_showTab);

(_display displayCtrl IDC_EDITOR_NAME) ctrlSetText (_settings getOrDefault ["name", ""]);
(_display displayCtrl IDC_EDITOR_INTENSITY) sliderSetPosition (_settings getOrDefault ["intensity", 0.75]);
(_display displayCtrl IDC_EDITOR_DURATION) ctrlSetText str (_settings getOrDefault ["duration", 60]);
(_display displayCtrl IDC_EDITOR_LIVE) cbSetChecked (_settings getOrDefault ["live", true]);

[_display, true] call FUNC(editor_showStatus);
GVAR(editor_statusHandle) = [{ [findDisplay IDD_EDITOR] call FUNC(editor_showStatus) }, 0.5] call CBA_fnc_addPerFrameHandler;
