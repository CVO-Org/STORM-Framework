// Autotest: run every suite once (or only those listed in suites.txt), then end the mission. init3DEN.sqf closes the game afterwards.
// To run the suites again from the debug console:  [] spawn autotest_fnc_runAll;
// To run some suites:                              [["example"]] spawn autotest_fnc_runAll;

if !( isServer ) exitWith {};

// The places of the tests on Altis (ATL). To move the mission to another terrain, only these and mission.sqm have to change.
// Around the start: next to the main airport. Flat, no trees or buildings within 80 m, but some of both behind that
autotest_base = [14420, 17060, 0];
// for the lightning: nothing within 130 m, land all around, and further from the start than a strike can be (600 m)
autotest_site = [13820, 16700, 0];

// A Zeus is never a target, so one that no test has made lets the tests of lightning and debris fail. This tells who made it:
// ACE and Zeus Enhanced keep theirs in a variable of the mission
// The tests can't go on without the player, so the RPT tells when and why they died
player addEventHandler ["Killed", {
    params ["_unit", "_killer", "_instigator"];
    diag_log text format ["[ AUTOTEST ]     ERROR: the player died during %1: killer %2, instigator %3, cause (ACE) %4, thirst %5, hunger %6, field rations %7",
        missionNamespace getVariable ["autotest_currentId", "-"], _killer, _instigator, _unit getVariable ["ace_medical_causeOfDeath", "-"],
        _unit getVariable ["acex_field_rations_thirst", 0], _unit getVariable ["acex_field_rations_hunger", 0],
        missionNamespace getVariable ["acex_field_rations_enabled", false]];
}];

[] spawn {
    private _known = [];
    while { true } do {
        {
            private _curator = _x;
            private _variables = allVariables missionNamespace select {
                private _value = missionNamespace getVariable [_x, 0];
                _value isEqualType objNull && { _value isEqualTo _curator }
            };
            diag_log text format ["[ AUTOTEST ]     new Zeus during %1: %2, unit %3, variables %4, owner %5, interface open: %6",
                missionNamespace getVariable ["autotest_currentId", "-"], _curator, getAssignedCuratorUnit _curator,
                _variables, _curator getVariable ["owner", ""], !isNull findDisplay 312];
        } forEach (allCurators - _known);
        _known = allCurators;
        uiSleep 0.5;
    };
};

[] spawn {
    // let the mission and other mods settle (CBA settings, postInit)
    if ( isClass (configFile >> "CfgPatches" >> "cba_settings") ) then {
        [{ missionNamespace getVariable ["cba_settings_ready", false] }, 60] call autotest_fnc_waitFor;
    };
    uiSleep 1;

    // only some suites: tools\autotest.ps1 -Suite a,b writes their names to suites.txt and deletes it after the run
    private _only = [];
    if ( fileExists "suites.txt" ) then {
        _only = ( (loadFile "suites.txt") splitString (", " + toString [9, 10, 13]) ) select { _x isNotEqualTo "" };
    };

    // Nobody plays this mission. Keys that are typed in another window can reach the game (28 December 2026), and Escape would pause it
    disableUserInput true;
    private _failed = [_only] call autotest_fnc_runAll;
    disableUserInput false;

    // after a pause the mission can only end without the pause menu
    if ( !isNull findDisplay 49 ) then { (findDisplay 49) closeDisplay 2 };

    // flag for init3DEN.sqf: the editor quits the game once the preview has ended
    uiNamespace setVariable ["autotest_done", true];
    endMission (["LOSER", "END1"] select (_failed isEqualTo 0));

    // uiSleep, not sleep: sleep stops while the game is paused
    uiSleep 10;
    diag_log text "[ AUTOTEST ]     mission still running 10 s after endMission - forcing the end";
    forceEnd;

    // rarely the end still waits for a click (26 December 2026: 98 minutes). The open displays show what for
    uiSleep 5;
    diag_log text format ["[ AUTOTEST ]     still here 5 s after forceEnd - displays %1, paused %2, focus %3", allDisplays, isGamePaused, isGameFocused];
};
