#include "..\script_component.hpp"

// insideBuilding: 0 outside, 1 inside
#define INSIDE 0.5
// metres above the eyes in which a roof counts, enough for a hangar
#define ROOF_HEIGHT 20

/*
* Author: Zorn
* Checks if the head of a unit is out in the weather. Not in a building, under a roof, in a closed vehicle or under water.
*
* Notes:
* - A vehicle is closed if there is a roof above this seat. So the back of a pickup is outside, and its cab isn't.
* - People never count as a roof. In a vehicle, the line can hit the unit itself although it is ignored.
* - Turned out, or with a parachute, is always outside, unless the vehicle itself is under a roof.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* The unit is outside <BOOL>
*
* Example:
* [player] call storm_core_fnc_isOutside
*
* Public: Yes
*/

params [ ["_unit", objNull, [objNull]] ];

if ( isNull _unit ) exitWith { false };

// in a vehicle only the roof counts
private _vehicle = objectParent _unit;
if ( isNull _vehicle && { insideBuilding _unit > INSIDE } ) exitWith { false };

private _eyes = eyePos _unit;
if ( surfaceIsWater _eyes && { (_eyes select 2) < 0 } ) exitWith { false };

private _open = isTurnedOut _unit || { _vehicle isKindOf "ParachuteBase" };

// the roof of a vehicle in a bend or on a slope isn't straight above
private _up = [vectorUp _vehicle, [0, 0, 1]] select (_open || { isNull _vehicle });

private _hits = lineIntersectsSurfaces [
    _eyes, _eyes vectorAdd (_up vectorMultiply ROOF_HEIGHT),
    _unit, [objNull, _vehicle] select _open,
    true, -1, "FIRE", "GEOM", false
];

(_hits findIf { !((_x select 2) isKindOf "CAManBase") }) isEqualTo -1
