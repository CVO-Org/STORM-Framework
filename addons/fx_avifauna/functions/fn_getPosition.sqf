#include "..\script_component.hpp"

// A flock never flies lower than this above the ground, in metres
#define CLEARANCE 12
// When startled: metres of the circle, at least and at most
#define CIRCLE_MIN 25
#define CIRCLE_MAX 60
// Between two plants: the arc to one side in parts of the distance and at most in metres, and the small turns in metres
#define ARC_SHARE 0.12
#define ARC_MAX 80
#define TURNS 8

/*
* Author: Zorn
* Returns where a flock is at a time: where it sits, or the point of its flight. Every machine and the server get the same place,
* because it only depends on the flight, the seed of the flock and the time. No path is straight.
*
* Notes:
* - A flight is [pattern, from ASL, to ASL, time of the take-off, seconds it takes, metres it rises], see
*   storm_fx_avifauna_fnc_takeOff.
* - "startle": one to two circles over the area that start and end in the plant.
* - Every other pattern goes from one place to the other in an arc to one side, with small turns, up and down again.
* - Before the take-off the flock is where it starts, after the flight where it ends.
*
* Arguments:
* 0: Position ASL where the flock sits, or will sit after its flight <ARRAY>
* 1: Flight, empty while it sits <ARRAY>
* 2: Seed of the flock <NUMBER>
* 3: Time <NUMBER> (default: CBA_missionTime)
*
* Return Value:
* Position ASL <ARRAY>
*
* Example:
* [_position, _flight, _seed] call storm_fx_avifauna_fnc_getPosition
*
* Public: No
*/

params ["_position", "_flight", "_seed", ["_time", CBA_missionTime]];

if ( _flight isEqualTo [] ) exitWith { _position };
_flight params ["_pattern", "_from", "_to", "_timeStart", "_duration", "_rise"];

private _progress = ((_time - _timeStart) / (_duration max 0.1)) max 0 min 1;
if ( _progress <= 0 ) exitWith { _from };
if ( _progress >= 1 ) exitWith { _to };

// 0 at both ends, 1 in the middle
private _bow = sin (180 * _progress);
private _side = [1, -1] select (_seed mod 2);

private _point = [];
if ( _pattern isEqualTo "startle" ) then {
    private _radius = (CIRCLE_MIN + (_seed random (CIRCLE_MAX - CIRCLE_MIN))) * _bow;
    private _heading = (_seed + 1) random 360;
    private _angle = _heading + 180 + _side * 360 * (1 + ((_seed + 2) random 1)) * _progress;
    _point = _from vectorAdd [
        _radius * (sin _heading + sin _angle),
        _radius * (cos _heading + cos _angle),
        _rise * _bow ^ 0.6
    ];
} else {
    private _line = _to vectorDiff _from;
    private _length = vectorMagnitude [_line select 0, _line select 1, 0];
    private _across = [(_line select 1) / (_length max 1), -(_line select 0) / (_length max 1), 0];
    private _offset = _side * ((ARC_SHARE * _length) min ARC_MAX) * _bow
        + TURNS * _bow * sin (360 * (2 + (_seed mod 3)) * _progress + _seed);
    _point = (_from vectorAdd (_line vectorMultiply _progress)) vectorAdd (_across vectorMultiply _offset) vectorAdd [0, 0, _rise * _bow ^ 0.5];
};

// over a hill the flock follows the ground, over the sea the water
_point set [2, (_point select 2) max (((getTerrainHeightASL _point) max 0) + CLEARANCE * _bow ^ 0.3)];
_point
