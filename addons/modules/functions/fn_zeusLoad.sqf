#include "..\script_component.hpp"

/*
* Author: Zorn
* onLoad of the Zeus dialog of the storm module. Shows the last input of this Zeus.
*
* Arguments:
* 0: Display <DISPLAY>
*
* Return Value:
* None
*
* Example:
* _this call storm_modules_fnc_zeusLoad
*
* Public: No
*/

// the script of the game for this kind of dialog: size, title, map in the background, closes when the module is deleted
with uiNamespace do { ["onLoad", _this, QGVAR(RscStorm)] call RscDisplayAttributes_script };

params ["_display"];

_display setVariable [QGVAR(logic), missionNamespace getVariable ["BIS_fnc_initCuratorAttributes_target", objNull]];

(missionNamespace getVariable [QGVAR(lastInput), [false, "", 600, 1]]) params ["", "_preset", "_duration", "_intensity", ["_effectPresets", []]];

[_display displayCtrl IDC_STORM_PRESET, _preset] call FUNC(fillPresets);
[_display displayCtrl IDC_STORM_DURATION,  _display displayCtrl IDC_STORM_DURATION_EDIT,  _duration / 60]         call FUNC(initSlider);
[_display displayCtrl IDC_STORM_INTENSITY, _display displayCtrl IDC_STORM_INTENSITY_EDIT, round (_intensity * 100)] call FUNC(initSlider);

{
    _x params ["", "_effect", "_idc"];
    private _index = _effectPresets findIf { ((["CfgStorm_EffectPresets", _x] call EFUNC(core,loadClass)) getOrDefault ["effect", ""]) == _effect };
    [_display displayCtrl _idc, _effectPresets param [_index, ""], _effect] call FUNC(fillEffectPresets);
} forEach STORM_EFFECTS;

(_display displayCtrl IDC_STORM_ACTION) lbSetCurSel 0;
[_display] call FUNC(zeusUpdate);
