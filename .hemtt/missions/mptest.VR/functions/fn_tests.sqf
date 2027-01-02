/*
* Author: Zorn
* The tests: the one source for the player tasks, the checklist and the report.
* Texts are stringtable keys (STR_mptest_<id>_...), so every player reads their own language.
* Ids are one letter and two digits, and are the test ids of the log lines. Don't reuse an id for another test.
* A test is a hash map:
*   id, title                  (needed)
*   task       false: no player task, the automatic checks do it (default: true)
*   group      key of the group the task belongs to
*   type       task icon (Task Framework)
*   why, who   why we test this, who is needed
*   steps      [[key], ...] done by the player, or [key, "server"/"client", {condition}]: the game detects it.
*              The condition gets [times of the detected steps] and runs on the server or on every client
*   expected   what should happen
*   question, answers  asked of the players: [[code, key, "PASS"/"FAIL"], ...]; without answers the game decides alone
*   reports    how many players have to say that it works (default: 1)
*   target     {object or position} of the task
*   links      [[key, expression], ...] in the text
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* call mptest_fnc_tests;
*
* Public: No
*/

#define GETTING_STARTED "STR_mptest_group_start"
#define STORMS "STR_mptest_group_storm"
#define WEATHER "STR_mptest_group_weather"

private _fnc_test = {
    params ["_id", "_group", "_type", "_steps", ["_more", []]];
    private _test = createHashMapFromArray [
        ["id", _id], ["group", _group], ["type", _type], ["steps", _steps],
        ["title", format ["STR_mptest_%1_title", _id]],
        ["why", format ["STR_mptest_%1_why", _id]],
        ["who", format ["STR_mptest_%1_who", _id]],
        ["expected", format ["STR_mptest_%1_expected", _id]]
    ];
    _test merge [createHashMapFromArray _more, true];
    _test
};

[
    ["E01", GETTING_STARTED, "wait", [
        ["STR_mptest_E01_1", "client", { missionNamespace getVariable ["mptest_checksDone", false] }]
    ]] call _fnc_test,

    // storms: only the unattended scenario (fn_scenarioStorm.sqf), no player tasks
    ["S01", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["S02", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["S03", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["S04", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["S05", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["S06", STORMS, "wait", [], [["task", false]]] call _fnc_test,

    // weather: the same, only with the option "weather" (fn_scenarioWeather.sqf)
    ["W01", WEATHER, "wait", [], [["task", false]]] call _fnc_test,
    ["W02", WEATHER, "wait", [], [["task", false]]] call _fnc_test,
    ["W03", WEATHER, "wait", [], [["task", false]]] call _fnc_test,
    ["W04", WEATHER, "wait", [], [["task", false]]] call _fnc_test,
    ["W05", WEATHER, "wait", [], [["task", false]]] call _fnc_test,

    // fog: only with the option "fog" (fn_scenarioFog.sqf)
    ["F01", WEATHER, "wait", [], [["task", false]]] call _fnc_test,
    ["F02", WEATHER, "wait", [], [["task", false]]] call _fnc_test,
    ["F03", WEATHER, "wait", [], [["task", false]]] call _fnc_test,
    ["P01", WEATHER, "wait", [], [["task", false]]] call _fnc_test,
    ["P02", WEATHER, "wait", [], [["task", false]]] call _fnc_test,
    ["P03", WEATHER, "wait", [], [["task", false]]] call _fnc_test,
    ["P04", WEATHER, "wait", [], [["task", false]]] call _fnc_test,
    ["P05", WEATHER, "wait", [], [["task", false]]] call _fnc_test,

    // AI skill: only with the option "skill" (fn_scenarioSkill.sqf)
    ["K01", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["K02", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["K03", STORMS, "wait", [], [["task", false]]] call _fnc_test,

    // modules: only with the option "modules" (fn_scenarioModules.sqf)
    ["M01", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["M02", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["M03", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["M04", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["M05", STORMS, "wait", [], [["task", false]]] call _fnc_test,

    // lightning: only with the option "lightning" (fn_scenarioLightning.sqf)
    ["L01", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["L02", STORMS, "wait", [], [["task", false]]] call _fnc_test,

    // places: only with the option "placement" (fn_scenarioPlacement.sqf)
    ["N01", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["N02", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["N03", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["N04", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["N05", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["N06", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["N07", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["N08", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["N09", STORMS, "wait", [], [["task", false]]] call _fnc_test,

    // birds: only with the option "birds" (fn_scenarioBirds.sqf)
    ["B01", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["B02", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["B03", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["B04", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["B05", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["B06", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["B07", STORMS, "wait", [], [["task", false]]] call _fnc_test,

    // debris: only with the option "debris" (fn_scenarioDebris.sqf)
    ["D01", STORMS, "wait", [], [["task", false]]] call _fnc_test,
    ["D02", STORMS, "wait", [], [["task", false]]] call _fnc_test
]
