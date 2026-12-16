#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: returns the altitude of the ground where most players are. It is the median, so a few players on a mountain or in an
* aircraft don't move the fog of all others.
*
* Arguments:
* None
*
* Return Value:
* Altitude in m above sea level, never below 0. -1 without players <NUMBER>
*
* Example:
* [] call storm_fx_weather_fnc_getPlayerAltitude
*
* Public: No
*/

private _players = (allPlayers - entities "HeadlessClient_F") select { alive _x };
if ( !isMultiplayer ) then { _players = [player] select { alive _x } };

// Zeus can be anywhere, unless there is nobody else
private _others = _players select { isNull getAssignedCuratorLogic _x };
if ( _others isNotEqualTo [] ) then { _players = _others };
if ( _players isEqualTo [] ) exitWith { -1 };

// the ground and not the player: the sea floor counts as sea level
private _altitudes = _players apply { (getTerrainHeightASL getPosASL _x) max 0 };
_altitudes sort true;

_altitudes select floor ((count _altitudes - 1) / 2)
