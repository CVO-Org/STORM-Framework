#include "..\script_component.hpp"

/*
* Author: Zorn
* OK button of the Zeus dialog. If something can't work as expected, it asks first. After "Cancel" the dialog is still open
* and nothing has changed.
*
* Arguments:
* 0: OK button <CONTROL>
*
* Return Value:
* Always true, so the game doesn't close the dialog by itself <BOOL>
*
* Example:
* _this call storm_modules_fnc_zeusConfirm
*
* Public: No
*/

params ["_button"];

private _display = ctrlParent _button;
private _preset = _display displayCtrl IDC_STORM_PRESET;

(["fog", "viewDistance", LLSTRING(value_ViewDistance), ctrlText (_display displayCtrl IDC_STORM_VIEW_DISTANCE)] call FUNC(readNumber)) params ["_viewDistance", "_problem"];

private _input = [
    lbCurSel (_display displayCtrl IDC_STORM_ACTION) isEqualTo 1,
    _preset lbData lbCurSel _preset,
    round (sliderPosition (_display displayCtrl IDC_STORM_DURATION) * 60),
    sliderPosition (_display displayCtrl IDC_STORM_INTENSITY) / 100,
    [
        [_display displayCtrl IDC_STORM_MODIFIERS] call FUNC(readModifiers),
        STORM_EFFECTS apply {
            private _combo = _display displayCtrl (_x select 2);
            _combo lbData lbCurSel _combo
        },
        _viewDistance
    ] call FUNC(joinModifiers)
];
_input params ["_stop", "_name", "_duration", "_intensity", "_modifiers"];

private _fnc_finish = {
    params ["_display", "_input"];
    GVAR(lastInput) = _input;
    _input call FUNC(send);
    _display closeDisplay 1;
};

private _warnings = if ( _stop ) then { [] } else { [_name, _duration, _intensity, overcast, _modifiers] call EFUNC(core,getWarnings) };
if ( !_stop && { _problem isNotEqualTo "" } ) then { _warnings = [_problem] + _warnings };

if ( _warnings isEqualTo [] ) exitWith {
    [_display, _input] call _fnc_finish;
    true
};

// the message of the game waits for the answer, so it has to be scheduled
[_display, _input, _warnings, _fnc_finish] spawn {
    params ["_display", "_input", "_warnings", "_fnc_finish"];
    disableSerialization;

    private _text = (_warnings + ["", LLSTRING(warning_question)]) joinString "<br/>";
    private _continue = [_text, LLSTRING(warning_title), LLSTRING(warning_continue), true, _display, false, false] call BIS_fnc_guiMessage;

    // the dialog can be gone, for example if the Zeus has died
    if ( !_continue || { isNull _display } ) exitWith {};
    [_display, _input] call _fnc_finish;
};

true
