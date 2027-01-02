#include "..\script_component.hpp"

// insideBuilding: 0 outside, 1 inside
#define INSIDE 0.5
// metres above the eyes in which a roof counts, enough for a hangar
#define ROOF_HEIGHT 20

/*
* Author: Zorn
* Checks if the object that the particles follow is a person in a building or under the roof of one.
*
* Notes:
* - Not storm_core_fnc_isOutside: that one is about the eyes. Here a tree must not count as a roof, or it would stop snowing in a
*   forest, and neither must a vehicle, because it moves too fast for places that have to be free.
*
* Arguments:
* 0: Object, see storm_core_fnc_getFollowObject <OBJECT>
*
* Return Value:
* It is inside <BOOL>
*
* Example:
* [player] call storm_core_particle_fnc_isInside
*
* Public: No
*/

params ["_object"];

if !( _object isKindOf "CAManBase" ) exitWith { false };
if ( insideBuilding _object > INSIDE ) exitWith { true };

private _eyes = eyePos _object;
!([_eyes, _eyes vectorAdd [0, 0, ROOF_HEIGHT]] call FUNC(isFree))
