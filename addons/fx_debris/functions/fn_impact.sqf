#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: a dangerous object has arrived. Does its damage, unless its storm has ended in the meantime.
*
* Arguments:
* 0: Flight <HASHMAP>
* 1: Values of the effect preset <HASHMAP>
* 2: Slot ID, "" for a single object without a storm <STRING>
* 3: Start of the slot when the object was sent, -1 without a storm <NUMBER>
*
* Return Value:
* None
*
* Example:
* [_flight, _values, "", -1] call storm_sfx_debris_fnc_impact
*
* Public: No
*/

params ["_flight", "_values", "_slot", "_storm"];

// also not if another storm uses the same slot by now
if ( (GETMGVAR(slots,createHashMap) getOrDefault [_slot, []] param [2, -1]) isNotEqualTo _storm ) exitWith {};

[_flight get "impact", _flight get "rest", _values] call FUNC(damageArea);
