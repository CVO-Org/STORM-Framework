#include "..\..\script_component.hpp"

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
* [false] call storm_dev_fnc_feedback_pause;
*
* Public: No
*/

params [["_last", false]];

[0] call EFUNC(core,stop);
private _end = diag_tickTime + 10;
waitUntil { uiSleep 0.2; isNil QEGVAR(core,state) || { diag_tickTime > _end } };
if !( isNil QEGVAR(core,state) ) then {
    GVAR(feedback_selftestFails) = GVAR(feedback_selftestFails) + 1;
    diag_log text "[ AUTOTEST ] [ FAIL     ] the storm didn't end within 10 s";
};

if ( _last ) exitWith {};

GVAR(feedback_status) set ["level", 0];
private _until = time + GVAR(feedback_pauseSeconds);
waitUntil {
    GVAR(feedback_status) set ["left", _until - time];
    sleep 0.5;
    time >= _until
};
GVAR(feedback_status) set ["left", 0];
