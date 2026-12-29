#include "..\script_component.hpp"

// the lids open fast and then slower and slower: below 1
#define OPENING_POWER 0.7

/*
* Author: Zorn
* How far the lids are closed at a point of a blink. They start and stop softly.
*
* Arguments:
* 0: Progress of the blink, 0..1 <NUMBER>
* 1: How far the lids close, 0..1 <NUMBER> (default: 1)
* 2: How far they are closed at the start <NUMBER> (default: 0)
* 3: How far they stay closed at the end <NUMBER> (default: 0)
* 4: Progress at which they are closed <NUMBER> (default: 0.3)
* 5: Progress at which they open again <NUMBER> (default: 0.45)
*
* Return Value:
* 0 open, 1 closed <NUMBER>
*
* Example:
* [0.3] call storm_sfx_blink_fnc_getClosure
*
* Public: No
*/

params ["_progress", ["_depth", 1], ["_from", 0], ["_until", 0], ["_closed", 0.3], ["_opens", 0.45]];

private _isClosing = _progress < _closed;
private _part = if ( _isClosing ) then { linearConversion [0, _closed, _progress, 0, 1, true] } else { (linearConversion [_opens, 1, _progress, 0, 1, true]) ^ OPENING_POWER };
_part = _part * _part * (3 - 2 * _part);

if ( _isClosing ) exitWith { _from + (_depth - _from) * _part };

_depth + (_until - _depth) * _part
