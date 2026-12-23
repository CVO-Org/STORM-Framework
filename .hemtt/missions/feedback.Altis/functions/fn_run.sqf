/*
* Author: Zorn
* The round: every storm preset one after the other, then the rating dialog.
*
* Self test: with a file selftest.txt in the mission folder (not in git) only the first two presets play, with 2 s per step,
* and the dialog fills itself in. The RPT then gets the same lines as tools\autotest.ps1 expects, and the game quits:
*   tools\autotest.ps1 -Mission feedback
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] spawn feedback_fnc_run;
*
* Public: No
*/

waitUntil { !isNull player && { time > 0 } };
if ( isClass (configFile >> "CfgPatches" >> "cba_settings") ) then {
    waitUntil { missionNamespace getVariable ["cba_settings_ready", false] };
};

feedback_selftest = fileExists "selftest.txt";
feedback_stepSeconds = [["feedback_stepSeconds", 18] call BIS_fnc_getParamValue, 2] select feedback_selftest;
feedback_pauseSeconds = [10, 1] select feedback_selftest;
feedback_command = "";
feedback_hold = false;
feedback_playing = false;
feedback_status = createHashMap;

private _utc = systemTimeUTC apply { [str _x, "0" + str _x] select (_x < 10) };
feedback_round = format ["R%1%2%3T%4%5%6", _utc select 0, _utc select 1, _utc select 2, _utc select 3, _utc select 4, _utc select 5];

private _date = date;
_date set [3, ["feedback_hour", 10] call BIS_fnc_getParamValue];
_date set [4, 0];
setDate _date;

player allowDamage false;
call feedback_fnc_spots;
[0] call feedback_fnc_setView;
call feedback_fnc_actions;
call feedback_fnc_hud;

// every storm preset of the mods and of this mission
private _presets = ["CfgStorm_Presets"] call storm_core_fnc_listPresets;
if ( (["feedback_skipRated", 0] call BIS_fnc_getParamValue) isEqualTo 1 ) then {
    private _rated = profileNamespace getVariable ["storm_feedback_ratings", createHashMap];
    _presets = _presets select { !(toLowerANSI (_x select 0) in _rated) };
};
if ( feedback_selftest ) then { _presets resize (2 min count _presets) };

[
    "start", feedback_round, "presets " + str count _presets, "step " + str feedback_stepSeconds,
    "hour " + str (date select 3), "clouds " + str (["feedback_clouds", 1] call BIS_fnc_getParamValue),
    "world " + worldName, "version " + getText (configFile >> "CfgPatches" >> "storm_main" >> "versionStr"),
    "selftest " + str feedback_selftest
] call feedback_fnc_log;
// self test lines carry "[ AUTOTEST ]", the only lines tools\autotest.ps1 reads; checks that fail count up feedback_selftestFails
feedback_selftestFails = 0;
if ( feedback_selftest ) then { diag_log text format ["[ AUTOTEST ] [ INIT     ] feedback self test: %1 presets", count _presets] };

private _saved = 0;
private _failed = 0;
private _quit = false;

{
    _x params ["_name", "_displayName"];
    feedback_status set ["preset", _displayName];
    feedback_status set ["index", _forEachIndex + 1];
    feedback_status set ["total", count _presets];

    private _done = false;
    while { !_done } do {
        private _result = [_name] call feedback_fnc_playPreset;
        if ( _result isEqualTo "done" ) then { _result = [_name, _displayName] call feedback_fnc_dialog };

        switch ( _result ) do {
            case "save": { _saved = _saved + 1; _done = true };
            case "skip": { ["skip", feedback_round, _name] call feedback_fnc_log; _done = true };
            case "quit": { _quit = true; _done = true };
            case "failed": { _failed = _failed + 1; _done = true };
            // "repeat": the same storm again, after a short break so the particles of the last run are gone
            default {};
        };
        [_done && { _forEachIndex isEqualTo (count _presets - 1) || _quit }] call feedback_fnc_pause;
    };

    if ( _quit ) then { break };
} forEach _presets;

feedback_status set ["preset", ""];
["done", feedback_round, "ratings " + str _saved] call feedback_fnc_log;
hint parseText format [localize "STR_feedback_done", _saved];

if ( feedback_selftest ) then {
    private _bad = ((count _presets) - _saved + feedback_selftestFails) min (count _presets);
    private _ok = _bad isEqualTo 0;
    diag_log text format ["[ AUTOTEST ] [ DONE     ] %1 / %2 successful - failed: %3 - skipped: 0", (count _presets) - _bad, count _presets, _bad];
    uiNamespace setVariable ["feedback_selftestDone", true];
    endMission (["LOSER", "END1"] select _ok);
    uiSleep 10;
    forceEnd;
};
