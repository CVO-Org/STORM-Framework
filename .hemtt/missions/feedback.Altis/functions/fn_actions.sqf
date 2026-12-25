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
* call feedback_fnc_actions;
*
* Public: No
*/

{
    _x params ["_key", "_code", "_condition", "_priority"];
    player addAction [localize ("STR_feedback_action_" + _key), _code, nil, _priority, false, true, "", _condition];
} forEach [
    ["view",     { [(feedback_viewIndex + 1) mod count feedback_spots] spawn feedback_fnc_setView }, "true", 9],
    ["next",     { feedback_command = "next" },     "feedback_playing && { (feedback_status get ""level"") < 1 }", 8.5],
    ["full",     { feedback_command = "full" },     "feedback_playing && { (feedback_status get ""level"") < 1 }", 8.4],
    ["hold",     { feedback_hold = true },          "feedback_playing && !feedback_hold", 8],
    ["continue", { feedback_hold = false },         "feedback_playing && feedback_hold", 8],
    ["rate",     { feedback_command = "rate" },     "feedback_playing", 7],
    ["repeat",   { feedback_command = "repeat" },   "feedback_playing", 6],
    ["skip",     { feedback_command = "skip" },     "feedback_playing", 5],
    ["quit",     { feedback_command = "quit" },     "feedback_playing", 0],
    ["open",     { feedback_command = "open" },     "feedback_looking", 10],
    ["list",     { feedback_command = "list" },     "feedback_idle", 10]
];
