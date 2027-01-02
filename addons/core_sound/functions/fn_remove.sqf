#include "..\script_component.hpp"

/*
* Author: Zorn
* onRemove of the effect "sound": stops the timer of a slot and deletes its helper object.
* A sound that is still playing is cut off. The long ones take up to 70 seconds and would howl on after the storm.
*
* Arguments:
* 0: Slot ID <STRING>
*
* Return Value:
* None
*
* Example:
* ["sound_storm_fx_wind_WindLong"] call storm_core_sound_fnc_remove
*
* Public: No
*/

params ["_slot"];

private _data = GETMGVAR(slots,createHashMap) getOrDefault [_slot, createHashMap];
if ( count _data isEqualTo 0 ) exitWith {};

[_data get "handle"] call CBA_fnc_removePerFrameHandler;
{ stopSound _x } forEach (_data get "playing");
deleteVehicle (_data get "source");
deleteVehicle (_data get "helper");

GVAR(slots) deleteAt _slot;
if ( count GVAR(slots) isEqualTo 0 ) then { GVAR(slots) = nil };
