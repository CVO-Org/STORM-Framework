#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Shows the running storm in the dialog, and on request the warnings for the storm of the dialog.
*
* Notes:
* - The warnings are only made new after a change: storm_core_fnc_getWarnings writes log lines for effects that can't be used.
*
* Arguments:
* 0: Dialog <DISPLAY>
* 1: Also the warnings and the intensity <BOOL> (default: false)
*
* Return Value:
* None
*
* Example:
* [_display, true] call storm_dev_fnc_editor_showStatus
*
* Public: No
*/

params [ ["_display", displayNull, [displayNull]], ["_withWarnings", false, [false]] ];

if ( isNull _display ) exitWith {};

private _status = if ( isNil QEGVAR(core,state) ) then {
    LLSTRING(editor_status_none)
} else {
    private _state = EGVAR(core,state);
    private _preset = ["CfgStorm_Presets", _state get "preset"] call EFUNC(core,loadClass);
    private _name = _preset getOrDefault ["displayname", ""];
    if ( _name isEqualTo "" ) then { _name = _state get "preset" };
    // after a stop the state has no preset, only the slots that fade out
    if ( _name isEqualTo "" ) then { _name = LLSTRING(editor_status_ends) };
    private _remaining = ceil (((_state get "timeEnd") - CBA_missionTime) max 0);
    private _transition = [LLSTRING(editor_status_holds), format [LLSTRING(editor_status_transition), _remaining]] select (_remaining > 0);
    format [LLSTRING(editor_status_running), _name, count (_state get "slots"), _transition]
};
(_display displayCtrl IDC_EDITOR_STATUS) ctrlSetStructuredText parseText _status;

if ( !_withWarnings ) exitWith {};

private _settings = uiNamespace getVariable [EDITOR_SETTINGS, createHashMap];
private _intensity = _settings getOrDefault ["intensity", 0.75];
(_display displayCtrl IDC_EDITOR_INTENSITY_TEXT) ctrlSetText format ["%1 %2", round (_intensity * 100), "%"];

// the effects of the dialog with their presets and coef, as storm_core_fnc_getWarnings does for a storm. An effect without presets
// is switched off and has no warnings. Changed values aren't in the warnings, the presets of the mod are asked
private _warnings = [];
{
    private _target = (_intensity * (_y get "coef")) max 0 min 1;
    if ( _target isEqualTo 0 ) then { continue };
    {
        private _resolved = [_x] call EFUNC(core,resolveEffectPreset);
        if ( _resolved isEqualTo [] ) then { continue };
        private _texts = [_resolved select 0, "getwarnings", [_resolved select 2, _target, _settings getOrDefault ["duration", 60], overcast]] call EFUNC(core,callEffect);
        if ( !isNil "_texts" ) then { { _warnings pushBackUnique _x } forEach _texts };
    } forEach (_y get "presets");
} forEach (_settings getOrDefault ["effects", createHashMap]);
private _text = if ( _warnings isEqualTo [] ) then { LLSTRING(editor_warnings_none) } else { _warnings joinString "<br/>" };
(_display displayCtrl IDC_EDITOR_WARNINGS) ctrlSetStructuredText parseText _text;
