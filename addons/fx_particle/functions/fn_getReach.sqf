#include "..\script_component.hpp"

// metres around the player in which there are always particles
#define REACH_MIN 15

/*
* Author: Zorn
* In dense fog, particles far away cost performance and nobody sees them. Returns how far from the player they should start, and how
* many of them are enough.
*
* Notes:
* - The number goes down as much as the radius. So it is as dense as before where one can see.
* - Only for presets that spread their particles: with a circleRadius in CfgCloudlets, or with places (holdTime and placeRadius).
*
* Arguments:
* 0: Effect preset <HASHMAP>
* 1: Class in CfgCloudlets <STRING>
* 2: How far one can see in metres <NUMBER>
*
* Return Value:
* [metres, 0 if the preset doesn't spread its particles; share of the particles, 0..1] <ARRAY>
*
* Example:
* [_preset, "storm_fx_particle_Dust_100", 30] call storm_fx_particle_fnc_getReach
*
* Public: No
*/

params ["_preset", "_cloudlet", "_visibility"];

private _full = if ( _preset get "holdtime" > 0 ) then { _preset get "placeradius" } else { getNumber (configFile >> "CfgCloudlets" >> _cloudlet >> "circleRadius") };
if ( _full <= 0 ) exitWith { [0, 1] };

private _reach = _full min (_visibility max REACH_MIN);
[_reach, _reach / _full]
