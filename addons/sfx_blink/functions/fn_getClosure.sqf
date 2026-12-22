#include "..\script_component.hpp"

// parts of a blink: the eye is closed from CLOSED to OPENS. It closes faster than it opens
#define CLOSED 0.3
#define OPENS 0.45

/*
* Author: Zorn
* Calculates how far the eye is closed in the course of a blink. Open at both ends.
*
* Arguments:
* 0: Progress of the blink, 0 to 1 <NUMBER>
*
* Return Value:
* 0 open, 1 closed <NUMBER>
*
* Example:
* [0.1] call storm_sfx_blink_fnc_getClosure
*
* Public: No
*/

params ["_progress"];

(linearConversion [0, CLOSED, _progress, 0, 1, true]) min (linearConversion [OPENS, 1, _progress, 1, 0, true])
