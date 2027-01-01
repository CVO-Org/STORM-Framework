#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Plays one storm preset on dry ground, from normal weather up to full strength, with the steps and the time per step of storm_dev_feedback_speeds (fn_run.sqf). The storm stays at the last step
* afterwards, so it is still there while the dialog is open.
* The actions of the player (fn_actions.sqf) can hold a step, go on to the next one or straight to 100 %,
* rate now, play the storm again, skip it or go back to the list.
*
* Arguments:
* 0: Storm preset <STRING>
*
* Return Value:
* "done" (also after "rate"), "repeat", "skip", "quit" or "failed" when the preset can't be used <STRING>
*
* Example:
* ["storm_presets_Sandstorm"] call storm_dev_fnc_feedback_playPreset;
*
* Public: No
*/

// seconds from one step to the next. The first one has a time of its own, to see how the storm begins
#define TRANSITION 4
// seconds of normal weather before the storm, to compare
#define CALM 3

params ["_name"];

if ( count (["CfgStorm_Presets", _name] call EFUNC(core,getPreset)) isEqualTo 0 ) exitWith {
    diag_log text format ["[ AUTOTEST ] [ FAIL     ] preset %1 can't be used, see the warning above", _name];
    "failed"
};

GVAR(feedback_command) = "";
GVAR(feedback_hold) = false;
GVAR(feedback_playing) = true;
[_name] call FUNC(feedback_clouds);
// burnt spots and craters of the last storm would stay for minutes
[] call EFUNC(core,clearMarks);
// dry ground for every storm: after rain the steps sound wet for a long time, also in the next storm
private _humidity = humidity;
setHumidity 0;
["storm", GVAR(feedback_round), _name, "humidity before " + str _humidity] call FUNC(feedback_log);
if ( GVAR(feedback_selftest) ) then {
    uiSleep 0.5;
    [_humidity > 0 && { humidity < 0.05 }, format ["the storm starts on dry ground, humidity %1 before and %2 now", _humidity, humidity]] call FUNC(feedback_selftestCheck);
};

private _result = "done";
(GVAR(feedback_speeds) select GVAR(feedback_speed)) params ["", "_levels", "_seconds", "_start"];
GVAR(feedback_status) set ["level", 0];
GVAR(feedback_status) set ["left", CALM + _start + count _levels * _seconds];
sleep CALM;
private _step = 0;
while { _step < count _levels } do {
    private _level = _levels select _step;
    private _isStart = _step isEqualTo 0;
    [_name, [TRANSITION, _start] select _isStart, _level] call EFUNC(core,request);
    GVAR(feedback_status) set ["level", _level];

    if ( GVAR(feedback_selftest) && _isStart ) then {
        private _first = call FUNC(feedback_getLevel);
        uiSleep (_start / 2);
        private _half = call FUNC(feedback_getLevel);
        [_first < 0.1 * _level && { _half > 0.2 * _level } && { _half < 0.8 * _level }, format ["the storm rises from 0: %1 at first, %2 after half of the time, up to %3", _first, _half, _level]] call FUNC(feedback_selftestCheck);
    };

    // sleep, not uiSleep: the time stands still while the game is paused
    private _left = _seconds + ([0, _start] select _isStart);
    while { _left > 0 && { GVAR(feedback_command) isEqualTo "" } } do {
        GVAR(feedback_status) set ["left", _left + (count _levels - 1 - _step) * _seconds];
        sleep 0.5;
        if !( GVAR(feedback_hold) ) then { _left = _left - 0.5 };
    };

    private _command = GVAR(feedback_command);
    GVAR(feedback_command) = "";
    if ( _command in ["next", "full"] ) then { GVAR(feedback_hold) = false };
    if !( _command in ["", "next", "full"] ) then {
        // "rate": straight to the dialog, at the intensity of this step
        _result = [_command, "done"] select (_command isEqualTo "rate");
        break
    };
    _step = [_step + 1, count _levels - 1] select (_command isEqualTo "full");
};

GVAR(feedback_playing) = false;
GVAR(feedback_hold) = false;
GVAR(feedback_command) = "";
GVAR(feedback_status) set ["left", 0];
_result
