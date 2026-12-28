#include "..\script_component.hpp"

/*
* Author: Zorn
* The actions in the scroll menu of the player. They also work in the car.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call storm_feedback_fnc_actions;
*
* Public: No
*/

{
    _x params ["_text", "_code", "_condition", "_priority"];
    player addAction [_text, _code, nil, _priority, false, true, "", _condition];
} forEach [
    [LLSTRING(action_view),     { [(GVAR(viewIndex) + 1) mod count GVAR(spots)] spawn FUNC(setView) }, "true", 9],
    [LLSTRING(action_next),     { GVAR(command) = "next" },     "storm_feedback_playing && { (storm_feedback_status get ""level"") < 1 }", 8.5],
    [LLSTRING(action_full),     { GVAR(command) = "full" },     "storm_feedback_playing && { (storm_feedback_status get ""level"") < 1 }", 8.4],
    [LLSTRING(action_hold),     { GVAR(hold) = true },          "storm_feedback_playing && !storm_feedback_hold", 8],
    [LLSTRING(action_continue), { GVAR(hold) = false },         "storm_feedback_playing && storm_feedback_hold", 8],
    [LLSTRING(action_rate),     { GVAR(command) = "rate" },     QGVAR(playing), 7],
    [LLSTRING(action_repeat),   { GVAR(command) = "repeat" },   QGVAR(playing), 6],
    [LLSTRING(action_skip),     { GVAR(command) = "skip" },     QGVAR(playing), 5],
    [LLSTRING(action_quit),     { GVAR(command) = "quit" },     QGVAR(playing), 0],
    [LLSTRING(action_open),     { GVAR(command) = "open" },     QGVAR(looking), 10],
    [LLSTRING(action_list),     { GVAR(command) = "list" },     QGVAR(idle), 10]
];
