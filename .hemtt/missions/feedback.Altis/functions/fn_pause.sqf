/*
* Author: Zorn
* Ends the storm at once and waits a little, so the particles of one storm are gone before the next one starts.
*
* Arguments:
* 0: Last storm of the round, then there is no wait <BOOL>
*
* Return Value:
* None
*
* Example:
* [false] call feedback_fnc_pause;
*
* Public: No
*/

params [["_last", false]];

[0] call storm_core_fnc_stop;
private _end = diag_tickTime + 10;
waitUntil { uiSleep 0.2; isNil "storm_core_state" || { diag_tickTime > _end } };
if !( isNil "storm_core_state" ) then {
    feedback_selftestFails = feedback_selftestFails + 1;
    diag_log text "[ AUTOTEST ] [ FAIL     ] the storm didn't end within 10 s";
};

if ( _last ) exitWith {};

feedback_status set ["level", 0];
private _until = time + feedback_pauseSeconds;
waitUntil {
    feedback_status set ["left", _until - time];
    sleep 0.5;
    time >= _until
};
feedback_status set ["left", 0];
