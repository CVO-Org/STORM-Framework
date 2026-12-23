/*
* Author: Zorn
* Plays one storm preset: 20, 40, 60, 80 and 100 % intensity, feedback_stepSeconds each. The storm stays at 100 % afterwards,
* so it is still there while the dialog is open.
* The actions of the player (fn_actions.sqf) can hold a step, play the storm again, skip it or end the round.
*
* Arguments:
* 0: Storm preset <STRING>
*
* Return Value:
* "done" (also after "rate"), "repeat", "skip", "quit" or "failed" when the preset can't be used <STRING>
*
* Example:
* ["storm_presets_Sandstorm"] call feedback_fnc_playPreset;
*
* Public: No
*/

#define LEVELS [0.2, 0.4, 0.6, 0.8, 1]
// seconds from one step to the next. The first step is there at once
#define TRANSITION 4

params ["_name"];

if ( count (["CfgStorm_Presets", _name] call storm_core_fnc_getPreset) isEqualTo 0 ) exitWith {
    diag_log text format ["[ AUTOTEST ] [ FAIL     ] preset %1 can't be used, see the warning above", _name];
    "failed"
};

feedback_command = "";
feedback_hold = false;
feedback_playing = true;
[_name] call feedback_fnc_clouds;
["storm", feedback_round, _name] call feedback_fnc_log;

private _result = "done";
private _levels = LEVELS;
{
    private _step = _forEachIndex;
    [_name, [0, TRANSITION] select (_step > 0), _x] call storm_core_fnc_request;
    feedback_status set ["level", _x];

    // sleep, not uiSleep: the time stands still while the game is paused
    private _left = feedback_stepSeconds;
    while { _left > 0 && { feedback_command isEqualTo "" } } do {
        feedback_status set ["left", _left + (count _levels - 1 - _step) * feedback_stepSeconds];
        sleep 0.5;
        if !( feedback_hold ) then { _left = _left - 0.5 };
    };

    if ( feedback_command isNotEqualTo "" ) then {
        // "rate": straight to the dialog, at the intensity of this step
        _result = [feedback_command, "done"] select (feedback_command isEqualTo "rate");
        break
    };
} forEach _levels;

feedback_playing = false;
feedback_hold = false;
feedback_command = "";
feedback_status set ["left", 0];
_result
