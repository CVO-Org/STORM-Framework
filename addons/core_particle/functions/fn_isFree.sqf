#include "..\script_component.hpp"

// GEOM, because VIEW has no window panes. A line through a forest hits several trees before the roof behind them
#define HITS 5

/*
* Author: Zorn
* Checks if there is no part of a building between two points. Trees, people, vehicles and the ground don't count.
*
* Arguments:
* 0: From, ASL <ARRAY>
* 1: To, ASL <ARRAY>
*
* Return Value:
* No building in between <BOOL>
*
* Example:
* [eyePos player, eyePos player vectorAdd [0, 0, 20]] call storm_core_particle_fnc_isFree
*
* Public: No
*/

params ["_from", "_to"];

// the second object is the building if the first one is only a part of it, for example a door
(lineIntersectsSurfaces [_from, _to, objNull, objNull, true, HITS, "GEOM", "FIRE"] findIf {
    (_x select 2) isKindOf "Building" || { (_x select 3) isKindOf "Building" }
}) isEqualTo -1
