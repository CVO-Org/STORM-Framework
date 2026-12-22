#include "..\script_component.hpp"

// a smaller change of the angle in degrees isn't worth a new command
#define MIN_CHANGE 2

/*
* Author: Zorn
* Lets the needle of the player's compass swing, or gives the normal compass back.
*
* Notes:
* - storm_sfx_interference_compass holds the values that are active. It is nil with a normal compass.
* - A command may start the pause of the needle anew (not known). So during a transition the next one comes after two of the
*   longest pauses at the earliest, otherwise the needle would hardly move. The update runs every second and catches up.
* - The game can't return the current values. So a compass that the mission has changed itself is a normal one after the storm.
*
* Arguments:
* 0: Largest angle to both sides in degrees. Less than 2 is a normal compass <NUMBER>
* 1: Seconds until the next change, at least <NUMBER> (default: 1)
* 2: Seconds until the next change, at most <NUMBER> (default: 1)
*
* Return Value:
* None
*
* Example:
* [90, 1, 3] call storm_sfx_interference_fnc_setCompass
*
* Public: No
*/

params ["_angle", ["_pauseMin", 1], ["_pauseMax", 1]];

if ( _angle < MIN_CHANGE ) exitWith {
    if ( isNil QGVAR(compass) ) exitWith {};
    setCompassOscillation [-1, 0, 0];
    GVAR(compass) = nil;
    GVAR(compassTime) = nil;
};

private _old = missionNamespace getVariable [QGVAR(compass), [0, 0, 0]];
private _lastTime = missionNamespace getVariable [QGVAR(compassTime), 0];
_old params ["_oldAngle", "_oldMin", "_oldMax"];
private _samePauses = _pauseMin isEqualTo _oldMin && { _pauseMax isEqualTo _oldMax };
if ( _samePauses && { abs (_angle - _oldAngle) < MIN_CHANGE || { CBA_missionTime - _lastTime < 2 * _pauseMax } } ) exitWith {};

setCompassOscillation [rad _angle, _pauseMin, _pauseMax];
GVAR(compass) = [_angle, _pauseMin, _pauseMax];
GVAR(compassTime) = CBA_missionTime;
