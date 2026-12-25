#include "..\script_component.hpp"

// parts of a blink: the lids are at their deepest from CLOSED to OPENS. They close faster than they open
#define CLOSED 0.3
#define OPENS 0.45

/*
* Author: Zorn
* How far the lids are closed at a point of a blink. They start and stop softly.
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

private _isClosing = _progress < CLOSED;
private _part = if ( _isClosing ) then { linearConversion [0, CLOSED, _progress, 0, 1, true] } else { linearConversion [OPENS, 1, _progress, 0, 1, true] };
_part = _part * _part * (3 - 2 * _part);

if ( _isClosing ) exitWith { _from + (_depth - _from) * _part };

_depth + (_until - _depth) * _part
