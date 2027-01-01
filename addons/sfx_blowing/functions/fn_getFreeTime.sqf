#include "..\script_component.hpp"

// metres above the ground without a roof
#define ROOF 20

/*
* Author: Zorn
* Server: for how many seconds something can fly downwind from a spot until a wall, a tree or the ground is in its way. None under a roof.
*
* Arguments:
* 0: Start ASL <ARRAY>
* 1: Metres above the start for the line that looks for walls <NUMBER>
* 2: Velocity in m/s <ARRAY>
* 3: Seconds to look ahead <NUMBER>
*
* Return Value:
* Seconds, 0 under a roof <NUMBER>
*
* Example:
* [getPosASL player, 0.5, wind, 5] call storm_sfx_blowing_fnc_getFreeTime
*
* Public: No
*/

params ["_start", "_height", "_velocity", "_seconds"];

if ( lineIntersectsSurfaces [_start, _start vectorAdd [0, 0, ROOF]] isNotEqualTo [] ) exitWith { 0 };

private _from = _start vectorAdd [0, 0, _height];
private _to = _from vectorAdd (_velocity vectorMultiply _seconds);
private _hits = lineIntersectsSurfaces [_from, _to];
if ( _hits isEqualTo [] ) exitWith { _seconds };

_seconds * (_from distance (_hits select 0 select 0)) / (_from distance _to)
