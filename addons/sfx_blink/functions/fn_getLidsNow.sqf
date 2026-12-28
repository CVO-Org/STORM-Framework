#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: how far the lids are closed right now, also while the game still moves them to the last value.
*
* Arguments:
* None
*
* Return Value:
* 0 open, 1 closed <NUMBER>
*
* Example:
* [] call storm_sfx_blink_fnc_getLidsNow
*
* Public: No
*/

if ( isNil QGVAR(lids) ) exitWith { 0 };
GVAR(lids) params ["_closure", "", "_from", "_time"];

if ( _time <= 0 ) exitWith { _closure };
linearConversion [0, _time, diag_tickTime - GVAR(lidsShown), _from, _closure, true]
