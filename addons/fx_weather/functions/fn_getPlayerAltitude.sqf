#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: returns the altitude of the ground where most players are. It is the median, so a few players on a mountain or in an
* aircraft don't move the fog of all others. Who counts as a player is the rule of storm_core_placement_fnc_getTargets.
*
* Arguments:
* None
*
* Return Value:
* Altitude in m above sea level, never below 0. -1 if nobody counts <NUMBER>
*
* Example:
* [] call storm_fx_weather_fnc_getPlayerAltitude
*
* Public: No
*/

private _players = [] call EFUNC(core_placement,getTargets);
if ( _players isEqualTo [] ) exitWith { -1 };

// the ground and not the player: the sea floor counts as sea level
private _altitudes = _players apply { (getTerrainHeightASL getPosASL _x) max 0 };
_altitudes sort true;

_altitudes select floor ((count _altitudes - 1) / 2)
