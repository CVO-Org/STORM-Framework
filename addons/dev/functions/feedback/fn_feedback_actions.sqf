#include "..\..\script_component.hpp"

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
* call storm_dev_fnc_feedback_actions;
*
* Public: No
*/

{
    _x params ["_text", "_code", "_condition", "_priority"];
    player addAction [_text, _code, nil, _priority, false, true, "", _condition];
} forEach [
    [LLSTRING(feedback_action_view),     { [(GVAR(feedback_viewIndex) + 1) mod count GVAR(feedback_spots)] spawn FUNC(feedback_setView) }, "true", 9],
    [LLSTRING(feedback_action_next),     { GVAR(feedback_command) = "next" },     "storm_dev_feedback_playing && { (storm_dev_feedback_status get ""level"") < 1 }", 8.5],
    [LLSTRING(feedback_action_full),     { GVAR(feedback_command) = "full" },     "storm_dev_feedback_playing && { (storm_dev_feedback_status get ""level"") < 1 }", 8.4],
    [LLSTRING(feedback_action_hold),     { GVAR(feedback_hold) = true },          "storm_dev_feedback_playing && !storm_dev_feedback_hold", 8],
    [LLSTRING(feedback_action_continue), { GVAR(feedback_hold) = false },         "storm_dev_feedback_playing && storm_dev_feedback_hold", 8],
    [LLSTRING(feedback_action_rate),     { GVAR(feedback_command) = "rate" },     QGVAR(feedback_playing), 7],
    [LLSTRING(feedback_action_repeat),   { GVAR(feedback_command) = "repeat" },   QGVAR(feedback_playing), 6],
    [LLSTRING(feedback_action_skip),     { GVAR(feedback_command) = "skip" },     QGVAR(feedback_playing), 5],
    [LLSTRING(feedback_action_quit),     { GVAR(feedback_command) = "quit" },     QGVAR(feedback_playing), 0],
    [LLSTRING(feedback_action_open),     { GVAR(feedback_command) = "open" },     QGVAR(feedback_looking), 10],
    [LLSTRING(feedback_action_list),     { GVAR(feedback_command) = "list" },     QGVAR(feedback_idle), 10]
];
