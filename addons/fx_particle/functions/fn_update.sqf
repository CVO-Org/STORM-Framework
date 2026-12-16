#include "..\script_component.hpp"

// metres above the ground or sea from which the particles start around the player and not on the ground
#define AIRBORNE_HEIGHT 5

/*
* Author: Zorn
* onUpdate of the effect "particle": sets how many particles the source of a slot drops, and at which height.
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

// With a circle, the game puts new particles on the ground, no matter how high the source is. That is right for someone
// on foot, also in the hills, but an aircraft or the Zeus camera would fly above the storm
private _position = getPosASL ([] call EFUNC(core,getFollowObject));
private _airborne = (_position select 2) - ((getTerrainHeightASL _position) max 0) > AIRBORNE_HEIGHT;

private _cloudlet = configFile >> "CfgCloudlets" >> _preset get "cloudlet";
_source setParticleCircle [getNumber (_cloudlet >> "circleRadius"), getArray (_cloudlet >> "circleVelocity"), _airborne];
