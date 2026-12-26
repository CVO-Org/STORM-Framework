/*
* Author: Zorn
* The round: the list (fn_list.sqf), then the storm that was chosen or all of them one after the other, each with the rating dialog.
*
* Self test: with a file selftest.txt in the mission folder (not in git) only the first two presets play, with 2 s per step,
* and the list and the dialog answer themselves. Afterwards the first rating is opened again to see whether its answers are back. The RPT then gets the same lines as tools\autotest.ps1 expects, and the game quits:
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
// [text STR_feedback_speed_<name>, intensities, seconds for each, seconds from no storm to the first intensity]
feedback_speeds = [
    ["direct", [1], 30, 15],
    ["fast",   [0.2, 0.4, 0.6, 0.8, 1], 6, 6],
    ["normal", [0.2, 0.4, 0.6, 0.8, 1], 10, 10],
    ["slow",   [0.2, 0.4, 0.6, 0.8, 1], 18, 18]
];
feedback_speed = 1;
if ( feedback_selftest ) then { feedback_speeds = feedback_speeds apply { [_x select 0, _x select 1, 2, 4] } };
feedback_pauseSeconds = [10, 1] select feedback_selftest;
feedback_command = "";
feedback_hold = false;
feedback_playing = false;
feedback_idle = false;
feedback_looking = false;
feedback_temperatureNext = 0;
feedback_dialogOffset = [0, 0];
feedback_listIndex = 0;
feedback_status = createHashMap;

private _utc = systemTimeUTC apply { [str _x, "0" + str _x] select (_x < 10) };
feedback_round = format ["R%1%2%3T%4%5%6", _utc select 0, _utc select 1, _utc select 2, _utc select 3, _utc select 4, _utc select 5];

private _date = date;
_date set [3, ["feedback_hour", 10] call BIS_fnc_getParamValue];
_date set [4, 0];
setDate _date;

player allowDamage false;
call feedback_fnc_spots;
// start in the town
[(feedback_spots findIf { (_x select 0) isEqualTo "town" }) max 0] call feedback_fnc_setView;
call feedback_fnc_actions;
call feedback_fnc_hud;

// every storm preset of the mods and of this mission
feedback_presets = ["CfgStorm_Presets"] call storm_core_fnc_listPresets;
if ( feedback_selftest ) then { feedback_presets resize (2 min count feedback_presets) };

private _profile = str (profileNamespace getVariable ["storm_feedback_ratings", ""]);
// the last rating of each storm, of all rounds. The self test starts without any
feedback_ratings = [+(profileNamespace getVariable ["storm_feedback_ratings", createHashMap]), createHashMap] select feedback_selftest;

[
    "start", feedback_round, "presets " + str count feedback_presets,
    "hour " + str (date select 3), "clouds " + str (["feedback_clouds", 1] call BIS_fnc_getParamValue),
    "world " + worldName, "version " + getText (configFile >> "CfgPatches" >> "storm_main" >> "versionStr"),
    "selftest " + str feedback_selftest
] call feedback_fnc_log;
{ _y call feedback_fnc_logRating } forEach feedback_ratings;
// self test lines carry "[ AUTOTEST ]", the only lines tools\autotest.ps1 reads; checks that fail count up feedback_selftestFails
feedback_selftestFails = 0;
if ( feedback_selftest ) then { diag_log text format ["[ AUTOTEST ] [ INIT     ] feedback self test: %1 presets", count feedback_presets] };

private _saved = 0;

// plays the storms with these indexes and asks for a rating after each. Stops when the player wants to go back to the list
private _fnc_play = {
    params ["_indexes"];
    {
        private _index = _x;
        private _isLast = _forEachIndex isEqualTo (count _indexes - 1);
        (feedback_presets select _index) params ["_name", "_displayName"];
        feedback_listIndex = _index;
        feedback_status set ["preset", _displayName];
        feedback_status set ["index", _index + 1];
        feedback_status set ["total", count feedback_presets];

        private _result = "repeat";
        while { _result isEqualTo "repeat" } do {
            // wet ground, as after a storm with rain
            if ( feedback_selftest ) then { setHumidity 1; uiSleep 0.5 };
            _result = [_name] call feedback_fnc_playPreset;
            if ( _result isEqualTo "done" ) then { _result = [_name, _displayName] call feedback_fnc_dialog };
            if ( _result isEqualTo "save" ) then { _saved = _saved + 1 };
            if ( _result isEqualTo "skip" ) then { ["skip", feedback_round, _name] call feedback_fnc_log };
            // "repeat": the same storm again, after a short break so the particles of the last run are gone
            [_result isEqualTo "quit" || { _isLast && { _result isNotEqualTo "repeat" } }] call feedback_fnc_pause;
        };
        if ( _result isEqualTo "quit" ) then { break };
    } forEach _indexes;
    feedback_status set ["preset", ""];
};

private _all = [];
{ _all pushBack _forEachIndex } forEach feedback_presets;

while { true } do {
    (call feedback_fnc_list) params ["_action", "_index"];

    switch ( _action ) do {
        case "play":     { [[_index]] call _fnc_play };
        case "autoAll":  { [_all] call _fnc_play };
        case "autoFrom": { [_all select { _x >= _index }] call _fnc_play };
        case "autoOpen": { [_all select { count ([feedback_presets select _x select 0] call feedback_fnc_getRating) isEqualTo 0 }] call _fnc_play };
        case "edit":     {
            (feedback_presets select _index) params ["_name", "_displayName"];
            feedback_status set ["index", _index + 1];
            feedback_status set ["total", count feedback_presets];
            [_name, _displayName, true] call feedback_fnc_dialog;
        };
        // look around until the list is wanted again
        case "close":    {
            feedback_command = "";
            feedback_idle = true;
            waitUntil { uiSleep 0.2; feedback_command isEqualTo "list" };
            feedback_idle = false;
            feedback_command = "";
        };
    };

    if ( _action isEqualTo "end" || feedback_selftest ) then { break };
};

["done", feedback_round, "ratings " + str _saved] call feedback_fnc_log;

if ( feedback_selftest ) exitWith {
    private _count = count feedback_presets;
    if ( _count > 0 ) then {
        (feedback_presets select 0) params ["_name", "_displayName"];
        [_name, _displayName, true] call feedback_fnc_dialog;
    };
    // every place, also from one vehicle to the next and out of the helicopter
    private _places = feedback_spots apply { _x select 0 };
    {
        [_places find _x] call feedback_fnc_setView;
        uiSleep 2;
        switch ( _x ) do {
            case "car": {
                [driver feedback_vehicle isEqualTo player && { isOnRoad feedback_vehicle }, "the player drives a car on a road"] call feedback_fnc_selftestCheck;
                [vectorUp feedback_vehicle select 2 > 0.8, "the car stands on its wheels"] call feedback_fnc_selftestCheck;
            };
            case "heli": {
                uiSleep 10;
                private _height = (getPosATL feedback_vehicle) select 2;
                [objectParent player isEqualTo feedback_vehicle && { driver feedback_vehicle isNotEqualTo player }, "the player sits next to the pilot"] call feedback_fnc_selftestCheck;
                [_height > 40 && { _height < 150 }, format ["the helicopter stays in the air, height %1 m", _height]] call feedback_fnc_selftestCheck;
            };
            default {
                private _distance = player distance2D (feedback_spots select feedback_viewIndex select 1);
                [isNull objectParent player && { _distance < 10 } && { (getPosATL player) select 2 < 3 }, format ["on foot at the place '%1', %2 m away", _x, _distance]] call feedback_fnc_selftestCheck;
            };
        };
    } forEach ["car", "heli", "field", "heli", "car", "forest", "hill", "town"];
    [isNull feedback_vehicle, "no vehicle is left"] call feedback_fnc_selftestCheck;

    // as at the next start. tools\feedback-report.ps1 must count each of them once
    [
        count feedback_ratings isEqualTo _count && { (values feedback_ratings) findIf { !(_x call feedback_fnc_logRating) } < 0 },
        "the saved ratings go to the RPT again"
    ] call feedback_fnc_selftestCheck;
    [str (profileNamespace getVariable ["storm_feedback_ratings", ""]) isEqualTo _profile, "the self test leaves the profile alone"] call feedback_fnc_selftestCheck;

    private _bad = (_count - _saved + feedback_selftestFails) min _count;
    private _ok = _bad isEqualTo 0;
    diag_log text format ["[ AUTOTEST ] [ DONE     ] %1 / %2 successful - failed: %3 - skipped: 0", _count - _bad, _count, _bad];
    uiNamespace setVariable ["feedback_selftestDone", true];
    endMission (["LOSER", "END1"] select _ok);
    uiSleep 10;
    forceEnd;
};

hint parseText format [localize "STR_feedback_done", _saved];
uiSleep 3;
endMission "END1";
