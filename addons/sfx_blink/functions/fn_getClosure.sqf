#include "..\script_component.hpp"

// parts of a blink: the lids are at their deepest from CLOSED to OPENS. They close faster than they open
#define CLOSED 0.3
#define OPENS 0.45

/*
* Author: Zorn
* How far the lids are closed at a point of a blink.
*
* Arguments:
* 0: Progress of the blink, 0..1 <NUMBER>
* 1: How far the lids close, 0..1 <NUMBER> (default: 1)
* 2: How far they are closed at the start <NUMBER> (default: 0)
* 3: How far they stay closed at the end <NUMBER> (default: 0)
*
* Return Value:
* 0 open, 1 closed <NUMBER>
*
* Example:
* [0.3] call storm_sfx_blink_fnc_getClosure
*
* Public: No
*/

params ["_progress", ["_depth", 1], ["_from", 0], ["_until", 0]];

if ( _progress < CLOSED ) exitWith { linearConversion [0, CLOSED, _progress, _from, _depth, true] };

linearConversion [OPENS, 1, _progress, _depth, _until, true]
