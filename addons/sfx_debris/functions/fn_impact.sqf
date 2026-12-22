#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: a dangerous object has arrived. Does its damage, unless its storm has ended in the meantime.
*
* Arguments:
* 0: Flight <HASHMAP>
* 1: Values of the effect preset <HASHMAP>
* 2: Slot ID, "" for a single object without a storm <STRING>
*
* Return Value:
* None
*
* Example:
* [_flight, _values, ""] call storm_sfx_debris_fnc_impact
*
* Public: No
*/

params ["_flight", "_values", "_slot"];

if ( _slot isNotEqualTo "" && { !(_slot in GETMGVAR(slots,createHashMap)) } ) exitWith {};

[_flight get "impact", _flight get "rest", _values] call FUNC(damageArea);
