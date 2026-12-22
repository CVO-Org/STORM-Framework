/*
* Author: Zorn
* The preset editor (#141): its action, the dialog with the storm area, Start, Live and Stop. The scenario itself isn't started here.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["editor"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

// see addons\editor\script_component.hpp
#define IDD_EDITOR 58200
#define IDC_EDITOR_BASE 58201
#define IDC_EDITOR_INTENSITY_TEXT 58204

#define STORM "fogtest_Static"

[
    ["Action and settings", {
        uiNamespace setVariable ["storm_editor_settings", nil];
        private _before = count actionIDs player;
        [] call storm_editor_fnc_init;
        ["action is added", [{ count actionIDs player > (_this select 0) }, 5, [_before]] call autotest_fnc_waitFor] call autotest_fnc_check;

        private _settings = uiNamespace getVariable ["storm_editor_settings", createHashMap];
        ["settings", ["name", "intensity", "duration", "live"] apply { _settings get _x }, ["myStorm", 0.75, 60, true]] call autotest_fnc_checkEqual;
        ["a base storm is chosen", (_settings get "base") isNotEqualTo ""] call autotest_fnc_check;
        _settings set ["base", STORM];
        _settings set ["duration", 0];
    }],

    ["Dialog", {
        disableSerialization;
        ["it opens", [] call storm_editor_fnc_open] call autotest_fnc_check;
        ["only once", [] call storm_editor_fnc_open, false] call autotest_fnc_checkEqual;
        private _display = findDisplay IDD_EDITOR;
        ["it is there", !isNull _display] call autotest_fnc_check;

        private _combo = _display displayCtrl IDC_EDITOR_BASE;
        ["base storm of the settings", _combo lbData lbCurSel _combo, STORM] call autotest_fnc_checkEqual;
        ["storms of the mod are listed", lbSize _combo > 5, lbSize _combo] call autotest_fnc_check;
        ["intensity as percent", ctrlText (_display displayCtrl IDC_EDITOR_INTENSITY_TEXT), "75 %"] call autotest_fnc_checkEqual;

        // the dialog doesn't send anything while it is filled
        uiSleep 0.5;
        ["no storm yet", isNil "storm_core_state"] call autotest_fnc_check;

        ["duration", "abc"] call storm_editor_fnc_changed;
        ["wrong duration is ignored", (uiNamespace getVariable "storm_editor_settings") get "duration", 0] call autotest_fnc_checkEqual;
        ["duration", " 30 "] call storm_editor_fnc_changed;
        ["duration in seconds", (uiNamespace getVariable "storm_editor_settings") get "duration", 30] call autotest_fnc_checkEqual;
        ["duration", "0"] call storm_editor_fnc_changed;

        ["intensity", 0.5] call storm_editor_fnc_changed;
        uiSleep 4;
        ["Live waits for a storm of the editor", isNil "storm_core_state"] call autotest_fnc_check;
    }],

    ["Start, Live and Stop", {
        ["start is sent", ["start"] call storm_editor_fnc_request] call autotest_fnc_check;
        ["storm runs", [{ !isNil "storm_core_state" }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["its preset", storm_core_state get "preset", STORM] call autotest_fnc_checkEqual;
        ["status follows the storm", !isNil "storm_editor_statusHandle"] call autotest_fnc_check;

        // three quick changes: one request after the last one
        private _revision = storm_core_revision;
        { ["intensity", _x] call storm_editor_fnc_changed; uiSleep 0.5 } forEach [0.6, 0.7, 0.8];
        uiSleep 1;
        ["nothing while changing", storm_core_revision, _revision] call autotest_fnc_checkEqual;
        ["Live sends once", [{ storm_core_revision > (_this select 0) }, 6, [_revision]] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 4;
        ["only once", storm_core_revision, _revision + 1] call autotest_fnc_checkEqual;
        ["with a short transition", round ((storm_core_state get "timeEnd") - (storm_core_state get "timeStart")), 3] call autotest_fnc_checkEqual;

        ["stop is sent", ["stop"] call storm_editor_fnc_request] call autotest_fnc_check;
        ["storm has ended", [{ isNil "storm_core_state" }, 20] call autotest_fnc_waitFor] call autotest_fnc_check;
        _revision = storm_core_revision;
        ["intensity", 0.4] call storm_editor_fnc_changed;
        uiSleep 4;
        ["no Live after Stop", storm_core_revision, _revision] call autotest_fnc_checkEqual;
    }],

    ["Everything is as before", {
        (findDisplay IDD_EDITOR) closeDisplay 2;
        ["dialog is closed", [{ isNull findDisplay IDD_EDITOR }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["status stops", isNil "storm_editor_statusHandle"] call autotest_fnc_check;
        { if ( (player actionParams _x) select 0 regexMatch ".*STORM.*" ) then { player removeAction _x } } forEach actionIDs player;
        uiNamespace setVariable ["storm_editor_settings", nil];
        storm_editor_running = nil;
        [5] call autotest_helper_fnc_checkClean;
    }]
]
