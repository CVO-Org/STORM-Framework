#include "..\script_component.hpp"

/*
* Author: Zorn
* onRemove of the effect "particle": deletes the sources of a slot, and the handlers with the last one.
* Particles that are already in the air live on until their time is up.
*
* Arguments:
* 0: Slot ID <STRING>
*
* Return Value:
* None
*
* Example:
* ["particle_storm_fx_particle_Snow"] call storm_fx_particle_fnc_remove
*
* Public: No
*/

params ["_slot"];

private _current = GETMGVAR(sources,createHashMap) getOrDefault [_slot, []];
if ( _current isEqualTo [] ) exitWith {};

{ deleteVehicle (_x select 0) } forEach (_current select 2);
GVAR(sources) deleteAt _slot;

if ( count GVAR(sources) > 0 ) exitWith {};

[GVAR(moveHandle)]  call CBA_fnc_removePerFrameHandler;
[GVAR(adaptHandle)] call CBA_fnc_removePerFrameHandler;
GVAR(moveHandle)  = nil;
GVAR(adaptHandle) = nil;
GVAR(fpsFactor)   = nil;
GVAR(sources)     = nil;
