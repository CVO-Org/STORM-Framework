#include "..\script_component.hpp"

// seconds of the flight per line. A straight flight needs fewer
#define STEP_ARC 0.25
#define STEP_STRAIGHT 1

// seconds after which a flight is given up: enough for the highest start with 10 m/s
#define TIME_LONGEST 60

// a surface that is steeper is a wall: vertical part of its normal
#define WALL 0.5
// metres from the wall where the object falls down, and how deep
#define WALL_GAP 0.5
#define WALL_HEIGHT 300

/*
* Author: Zorn
* Finds out where a flight ends: at the ground, a roof, a wall, a trunk or the sea. An object that hits a wall falls down from it.
* Units and vehicles don't stop an object.
*
* Notes:
* - Adds to the flight:
*   "time": seconds until the impact
*   "impact": position ASL of the impact
*   "rest", "restnormal": position ASL where it stays, and the direction of the surface there
*   "water": it stays in the water
*   "building": what it has hit, objNull for the ground
*
* Arguments:
* 0: Flight from storm_sfx_debris_fnc_aimFlight, is changed <HASHMAP>
*
* Return Value:
* The flight ends somewhere <BOOL>
*
* Example:
* [_flight] call storm_sfx_debris_fnc_traceFlight
*
* Public: No
*/

params ["_flight"];

private _step = [STEP_STRAIGHT, STEP_ARC] select ((_flight get "gravity") > 0);
private _from = _flight get "start";
private _time = 0;
private _hit = [];

// a start below a mountain would never hit it
if ( (_from select 2) <= getTerrainHeightASL _from ) exitWith { false };

while { _time < TIME_LONGEST } do {
    private _to = [_flight, _time + _step] call FUNC(getPoint);
    _hit = [_from, _to] call FUNC(traceLine);
    if ( _hit isNotEqualTo [] ) exitWith {
        _time = _time + _step * (_from vectorDistance (_hit select 0)) / (_from vectorDistance _to);
    };
    _from = _to;
    _time = _time + _step;
};

if ( _hit isEqualTo [] ) exitWith { false };

private _impact = _hit select 0;
_flight set ["building", _hit select 3];

if ( (_hit select 1 select 2) < WALL && { !(_hit select 2) } ) then {
    (_flight get "velocity") params ["_velocityX", "_velocityY"];
    private _edge = _impact vectorDiff ((vectorNormalized [_velocityX, _velocityY, 0]) vectorMultiply WALL_GAP);
    private _below = [_edge, _edge vectorDiff [0, 0, WALL_HEIGHT]] call FUNC(traceLine);
    if ( _below isNotEqualTo [] ) then { _hit = _below };
};

_flight set ["time", _time];
_flight set ["impact", _impact];
_flight set ["rest", _hit select 0];
_flight set ["restnormal", _hit select 1];
_flight set ["water", _hit select 2];
true
