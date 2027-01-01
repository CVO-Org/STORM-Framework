#include "..\..\script_component.hpp"

/*
* Author: Zorn
* A setting of the dialog has changed. Keeps it, updates the dialog, and with Live sends the change after a short pause.
*
* Notes:
* - Live only acts while a storm of the editor runs. It waits LIVE_DELAY seconds after the last change, so dragging a slider sends
*   one request, not one per step.
*
* Arguments:
* 0: Setting: "base", "name", "intensity", "duration", "live", "effect" (the effect shown), "effects" (presets, coef or values)
*    or "prefix" (of the class names in the export) <STRING>
* 1: Value, as the control gives it <ANY>
*
* Return Value:
* None
*
* Example:
* ["intensity", 0.5] call storm_dev_fnc_editor_changed
*
* Public: No
*/

params ["_key", "_value"];

// filling the dialog also raises these events
if ( !isNil QGVAR(editor_loading) ) exitWith {};

private _display = findDisplay IDD_EDITOR;
private _settings = uiNamespace getVariable [EDITOR_SETTINGS, createHashMap];

switch ( _key ) do {
    case "duration": {
        // seconds, as for storm_core_fnc_request. Anything else shows the last value again
        private _text = trim _value;
        private _seconds = parseNumber _text;
        if ( _text regexMatch "[0-9]+(\.[0-9]*)?" && { finite _seconds } ) then {
            _settings set ["duration", _seconds];
        };
        (_display displayCtrl IDC_EDITOR_DURATION) ctrlSetText str (_settings get "duration");
    };
    case "name": { _settings set ["name", trim _value] };
    // a new base storm starts again from its effects, without changes
    case "base": {
        _settings set ["base", _value];
        _settings set ["effects", [_value] call FUNC(editor_baseEffects)];
        _settings set ["values", createHashMap];
        _settings set ["active", createHashMap];
        _settings set ["entry", ""];
        [_display] call FUNC(editor_fillEffects);
        [_display] call FUNC(editor_showEffect);
    };
    case "effect": {
        _settings set ["effect", _value];
        [_display] call FUNC(editor_showEffect);
    };
    // letters, numbers and _, or nothing. Anything else shows the last prefix again
    case "prefix": {
        private _prefix = trim _value;
        if ( _prefix isEqualTo "" || { _prefix regexMatch "[a-z_][a-z0-9_]*/i" } ) then { _settings set ["prefix", _prefix] };
        (_display displayCtrl IDC_EDITOR_LIB_PREFIX) ctrlSetText (_settings getOrDefault ["prefix", "custom_"]);
    };
    // already kept by storm_dev_fnc_editor_changePresets and storm_dev_fnc_editor_setValue
    case "effects": {};
    default { _settings set [_key, _value] };
};

[_display, true] call FUNC(editor_showStatus);

if ( _key in ["base", "intensity", "effects"] && { _settings getOrDefault ["live", false] } && { !isNil QGVAR(editor_running) } ) then {
    GVAR(editor_liveToken) = diag_tickTime;
    [{
        params ["_token"];
        // Live may have been switched off in the meantime
        private _live = (uiNamespace getVariable [EDITOR_SETTINGS, createHashMap]) getOrDefault ["live", false];
        if ( _live && { _token isEqualTo GVAR(editor_liveToken) } && { !isNil QGVAR(editor_running) } ) then { ["live"] call FUNC(editor_request) };
    }, [GVAR(editor_liveToken)], LIVE_DELAY] call CBA_fnc_waitAndExecute;
};
