#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The round: the list (fn_list.sqf), then the storm that was chosen or all of them one after the other, each with the rating dialog.
*
* Self test: with a file selftest.txt in the mission folder (not in git, and never in the PBO), or with storm_dev_feedback_selftest
* = true in uiNamespace to test the scenario from the PBO, only the first two presets play, with 2 s per step,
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
* [] spawn storm_dev_fnc_feedback_run;
*
* Public: No
*/

if ( isMultiplayer ) exitWith { systemChat "STORM Feedback is for singleplayer." };
waitUntil { !isNull player && { time > 0 } };
if ( isClass (configFile >> "CfgPatches" >> "cba_settings") ) then {
    waitUntil { missionNamespace getVariable ["cba_settings_ready", false] };
};

GVAR(feedback_selftest) = fileExists "selftest.txt" || { uiNamespace getVariable [QGVAR(feedback_selftest), false] };
// [text, intensities, seconds for each, seconds from no storm to the first intensity]
GVAR(feedback_speeds) = [
    [LLSTRING(feedback_speed_direct), [1], 30, 15],
    [LLSTRING(feedback_speed_fast),   [0.2, 0.4, 0.6, 0.8, 1], 6, 6],
    [LLSTRING(feedback_speed_normal), [0.2, 0.4, 0.6, 0.8, 1], 10, 10],
    [LLSTRING(feedback_speed_slow),   [0.2, 0.4, 0.6, 0.8, 1], 18, 18]
];
GVAR(feedback_speed) = 1;
if ( GVAR(feedback_selftest) ) then { GVAR(feedback_speeds) = GVAR(feedback_speeds) apply { [_x select 0, _x select 1, 2, 4] } };
GVAR(feedback_pauseSeconds) = [10, 1] select GVAR(feedback_selftest);
GVAR(feedback_command) = "";
GVAR(feedback_hold) = false;
GVAR(feedback_playing) = false;
GVAR(feedback_idle) = false;
GVAR(feedback_looking) = false;
GVAR(feedback_temperatureNext) = 0;
GVAR(feedback_dialogOffset) = [0, 0];
GVAR(feedback_listIndex) = 0;
GVAR(feedback_status) = createHashMap;

private _utc = systemTimeUTC apply { [str _x, "0" + str _x] select (_x < 10) };
GVAR(feedback_round) = format ["R%1%2%3T%4%5%6", _utc select 0, _utc select 1, _utc select 2, _utc select 3, _utc select 4, _utc select 5];

call FUNC(feedback_setHour);

player allowDamage false;
call FUNC(feedback_spots);
// start in the town
[(GVAR(feedback_spots) findIf { (_x select 0) isEqualTo "town" }) max 0] call FUNC(feedback_setView);
call FUNC(feedback_actions);
call FUNC(feedback_hud);

// every storm preset of the loaded mods
GVAR(feedback_presets) = ["CfgStorm_Presets"] call EFUNC(core,listPresets);
if ( GVAR(feedback_selftest) ) then { GVAR(feedback_presets) resize (2 min count GVAR(feedback_presets)) };

private _profile = str (profileNamespace getVariable ["storm_dev_feedback_ratings", ""]);
// the last rating of each storm, of all rounds. The self test starts without any
GVAR(feedback_ratings) = [+(profileNamespace getVariable ["storm_dev_feedback_ratings", createHashMap]), createHashMap] select GVAR(feedback_selftest);

[
    "start", GVAR(feedback_round), "presets " + str count GVAR(feedback_presets),
    "hour " + str (date select 3), "clouds " + str GET_CLOUDS,
    "world " + worldName, "version " + getText (configFile >> "CfgPatches" >> "storm_main" >> "versionStr"),
    "selftest " + str GVAR(feedback_selftest)
] call FUNC(feedback_log);
{ _y call FUNC(feedback_logRating) } forEach GVAR(feedback_ratings);
// self test lines carry "[ AUTOTEST ]", the only lines tools\autotest.ps1 reads; checks that fail count up storm_dev_feedback_selftestFails
GVAR(feedback_selftestFails) = 0;
if ( GVAR(feedback_selftest) ) then { diag_log text format ["[ AUTOTEST ] [ INIT     ] feedback self test: %1 presets", count GVAR(feedback_presets)] };

private _saved = 0;

// plays the storms with these indexes and asks for a rating after each. Stops when the player wants to go back to the list
private _fnc_play = {
    params ["_indexes"];
    {
        private _index = _x;
        private _isLast = _forEachIndex isEqualTo (count _indexes - 1);
        (GVAR(feedback_presets) select _index) params ["_name", "_displayName"];
        GVAR(feedback_listIndex) = _index;
        GVAR(feedback_status) set ["preset", _displayName];
        GVAR(feedback_status) set ["index", _index + 1];
        GVAR(feedback_status) set ["total", count GVAR(feedback_presets)];

        private _result = "repeat";
        while { _result isEqualTo "repeat" } do {
            // wet ground, as after a storm with rain
            if ( GVAR(feedback_selftest) ) then { setHumidity 1; uiSleep 0.5 };
            _result = [_name] call FUNC(feedback_playPreset);
            if ( _result isEqualTo "done" ) then { _result = [_name, _displayName] call FUNC(feedback_dialog) };
            if ( _result isEqualTo "save" ) then { _saved = _saved + 1 };
            if ( _result isEqualTo "skip" ) then { ["skip", GVAR(feedback_round), _name] call FUNC(feedback_log) };
            // "repeat": the same storm again, after a short break so the particles of the last run are gone
            [_result isEqualTo "quit" || { _isLast && { _result isNotEqualTo "repeat" } }] call FUNC(feedback_pause);
        };
        if ( _result isEqualTo "quit" ) then { break };
    } forEach _indexes;
    GVAR(feedback_status) set ["preset", ""];
};

private _all = [];
{ _all pushBack _forEachIndex } forEach GVAR(feedback_presets);

while { true } do {
    (call FUNC(feedback_list)) params ["_action", "_index"];

    switch ( _action ) do {
        case "play":     { [[_index]] call _fnc_play };
        case "autoAll":  { [_all] call _fnc_play };
        case "autoFrom": { [_all select { _x >= _index }] call _fnc_play };
        case "autoOpen": { [_all select { count ([GVAR(feedback_presets) select _x select 0] call FUNC(feedback_getRating)) isEqualTo 0 }] call _fnc_play };
        case "edit":     {
            (GVAR(feedback_presets) select _index) params ["_name", "_displayName"];
            GVAR(feedback_status) set ["index", _index + 1];
            GVAR(feedback_status) set ["total", count GVAR(feedback_presets)];
            [_name, _displayName, true] call FUNC(feedback_dialog);
        };
        // look around until the list is wanted again
        case "close":    {
            GVAR(feedback_command) = "";
            GVAR(feedback_idle) = true;
            waitUntil { uiSleep 0.2; GVAR(feedback_command) isEqualTo "list" };
            GVAR(feedback_idle) = false;
            GVAR(feedback_command) = "";
        };
    };

    if ( _action isEqualTo "end" || GVAR(feedback_selftest) ) then { break };
};

["done", GVAR(feedback_round), "ratings " + str _saved] call FUNC(feedback_log);

if ( GVAR(feedback_selftest) ) exitWith {
    private _count = count GVAR(feedback_presets);
    if ( _count > 0 ) then {
        (GVAR(feedback_presets) select 0) params ["_name", "_displayName"];
        [_name, _displayName, true] call FUNC(feedback_dialog);
    };
    // every place, also from one vehicle to the next and out of the helicopter
    private _places = GVAR(feedback_spots) apply { _x select 0 };
    {
        [_places find _x] call FUNC(feedback_setView);
        uiSleep 2;
        switch ( _x ) do {
            case "car": {
                [driver GVAR(feedback_vehicle) isEqualTo player && { isOnRoad GVAR(feedback_vehicle) }, "the player drives a car on a road"] call FUNC(feedback_selftestCheck);
                [vectorUp GVAR(feedback_vehicle) select 2 > 0.8, "the car stands on its wheels"] call FUNC(feedback_selftestCheck);
            };
            case "heli": {
                uiSleep 10;
                private _height = (getPosATL GVAR(feedback_vehicle)) select 2;
                [objectParent player isEqualTo GVAR(feedback_vehicle) && { driver GVAR(feedback_vehicle) isNotEqualTo player }, "the player sits next to the pilot"] call FUNC(feedback_selftestCheck);
                [_height > 40 && { _height < 150 }, format ["the helicopter stays in the air, height %1 m", _height]] call FUNC(feedback_selftestCheck);
            };
            default {
                private _distance = player distance2D (GVAR(feedback_spots) select GVAR(feedback_viewIndex) select 1);
                [isNull objectParent player && { _distance < 10 } && { (getPosATL player) select 2 < 3 }, format ["on foot at the place '%1', %2 m away", _x, _distance]] call FUNC(feedback_selftestCheck);
            };
        };
    } forEach ["car", "heli", "field", "heli", "car", "forest", "hill", "town"];
    [isNull GVAR(feedback_vehicle), "no vehicle is left"] call FUNC(feedback_selftestCheck);

    // as at the next start. tools\feedback-report.ps1 must count each of them once
    [
        count GVAR(feedback_ratings) isEqualTo _count && { (values GVAR(feedback_ratings)) findIf { !(_x call FUNC(feedback_logRating)) } < 0 },
        "the saved ratings go to the RPT again"
    ] call FUNC(feedback_selftestCheck);
    // the text for GitHub: a row and the JSON of each storm
    private _text = [false] call FUNC(feedback_export);
    private _marker = "[storm][feedback] rating|";
    private _json = (_text splitString endl) select { _x select [0, count _marker] isEqualTo _marker } apply { fromJSON (_x select [count _marker]) };
    [count _json isEqualTo _count && { _json findIf { isNil "_x" || { !(_x isEqualType createHashMap) } } < 0 }, format ["the export has the data of every rating, %1 characters", count _text]] call FUNC(feedback_selftestCheck);
    [GVAR(feedback_presets) findIf { !((_x select 0) in _text) || { !((_x select 1) in _text) } } < 0, "the export names every storm"] call FUNC(feedback_selftestCheck);
    ["&#124; piped" in _text, "a | in a note doesn't break the table"] call FUNC(feedback_selftestCheck);
    {
        [isLocalized _x, "text of the scenario: " + localize _x] call FUNC(feedback_selftestCheck);
    } forEach [LSTRING(feedback_scenario), LSTRING(feedback_scenario_desc)];

    [str (profileNamespace getVariable ["storm_dev_feedback_ratings", ""]) isEqualTo _profile, "the self test leaves the profile alone"] call FUNC(feedback_selftestCheck);

    private _bad = (_count - _saved + GVAR(feedback_selftestFails)) min _count;
    private _ok = _bad isEqualTo 0;
    diag_log text format ["[ AUTOTEST ] [ DONE     ] %1 / %2 successful - failed: %3 - skipped: 0", _count - _bad, _count, _bad];
    uiNamespace setVariable [QGVAR(feedback_selftestDone), true];
    endMission (["LOSER", "END1"] select _ok);
    uiSleep 10;
    forceEnd;
};

hint parseText format [LLSTRING(feedback_done), _saved];
uiSleep 3;
endMission "END1";
