#include "..\script_component.hpp"

/*
* Author: Zorn
* onRemove of the effect "post": destroys the post-processing effect of a slot.
*
* Arguments:
* 0: Slot ID <STRING>
*
* Return Value:
* None
*
* Example:
* ["post_colorcorrections_0"] call storm_core_post_fnc_remove
*
* Public: No
*/

params ["_slot"];

private _current = GETMGVAR(handles,createHashMap) getOrDefault [_slot, []];
if ( _current isEqualTo [] ) exitWith {};

ppEffectDestroy (_current select 1);
GVAR(handles) deleteAt _slot;

if ( count GVAR(handles) isEqualTo 0 ) then { GVAR(handles) = nil };
