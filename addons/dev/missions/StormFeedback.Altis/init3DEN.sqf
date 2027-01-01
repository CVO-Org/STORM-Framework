// Starts the preview by itself, so "hemtt launch feedback" goes straight to the first storm.
// After a self test (selftest.txt, see storm_dev_fnc_feedback_run) it also closes the game, the same way as autotest.Altis.

// once per game session: init3DEN.sqf runs again when the preview returns to the editor
if ( uiNamespace getVariable ["storm_dev_feedback_started", false] ) exitWith {};
uiNamespace setVariable ["storm_dev_feedback_started", true];

add3DENEventHandler ["OnMissionPreviewEnd", {
    if !( uiNamespace getVariable ["storm_dev_feedback_selftestDone", false] ) exitWith {};

    [] spawn {
        uiSleep 1;

        // BIS_fnc_shutdown clicks the main menu's exit button - only works with the main menu on top
        ( findDisplay 0 ) displayAddEventHandler ["ChildDestroyed", {
            params ["_display", "_child", "_exitCode"];
            if ( ctrlIDD _child isNotEqualTo 313 ) exitWith {};
            diag_log text "[ AUTOTEST ]     editor closed - quitting the game";
            call BIS_fnc_shutdown;
        }];

        diag_log text "[ AUTOTEST ]     self test done - closing the editor";
        ( findDisplay 313 ) closeDisplay 2;
    };
}];

// a few seconds after the editor is up, so loading can catch up
[] spawn {
    waitUntil { !isNull findDisplay 313 };
    uiSleep 3;
    if !( is3DEN ) exitWith {};
    do3DENAction "MissionPreview";
};
