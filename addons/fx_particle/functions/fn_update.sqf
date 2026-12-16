#include "..\script_component.hpp"

/*
* Author: Zorn
* onUpdate of the effect "particle": sets how many particles the source of a slot drops.
* Runs every second, so a change of the client setting needs no handler of its own.
*
* Arguments:
* 0: Slot ID <STRING>
* 1: Effect preset <STRING>
* 2: Current intensity <NUMBER>
*
* Return Value:
* None
*
* Example:
* ["particle_storm_fx_particle_Snow", "storm_fx_particle_Snow", 0.5] call storm_fx_particle_fnc_update
*
* Public: No
*/

params ["_slot", "", "_intensity"];

// no source if the preset names an unknown cloudlet
private _current = GETMGVAR(sources,createHashMap) getOrDefault [_slot, []];
if ( _current isEqualTo [] ) exitWith {};

_current params ["", "_preset", "_source"];
_source setDropInterval ([_preset get "interval", _intensity] call FUNC(getInterval));
