#include "..\script_component.hpp"

#define MAX_TRIES 100

/*
* Author: Zorn
* Creates a post-processing effect with the next free priority. Every priority exists only once in the game, and
* creating an effect fails if another mod has it already.
*
* Arguments:
* 0: Effect type <STRING>
* 1: First priority to try <NUMBER>
*
* Return Value:
* Handle, -1 if it failed <NUMBER>
*
* Example:
* ["ColorCorrections", 1530] call storm_fx_post_fnc_createHandle
*
* Public: No
*/

params ["_type", "_priority"];

private _handle = -1;
for "_i" from 0 to (MAX_TRIES - 1) do {
    _handle = ppEffectCreate [_type, _priority + _i];
    if ( _handle >= 0 ) exitWith {};
};

_handle
