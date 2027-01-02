#include "..\script_component.hpp"

// A flock never flies lower than this above the ground, in metres. Only next to the plant it leaves or lands in, see CLIMB
#define CLEARANCE 12
// When startled: metres of the circle at most, picked between these two, and metres per second on it
#define CIRCLE_MIN 25
#define CIRCLE_MAX 60
#define CIRCLE_SPEED 9
// Between two plants: the arc to one side in parts of the distance and at most in metres. And the small turns: metres to
// each side, at most this part of the distance, and one turn per this many metres of the way
#define ARC_SHARE 0.12
#define ARC_MAX 80
#define TURNS 8
#define TURN_SHARE 0.05
#define TURN_LENGTH 120
// Metres per second that a flock climbs after its take-off and sinks before its landing. Half as fast again in between
#define CLIMB 3

/*
* Author: Zorn
* Returns where a flock is at a time: where it sits, or the point of its flight. Every machine and the server get the same place,
* because it only depends on the flight, the seed of the flock and the time. No path is straight.
*
* Notes:
* - A flight is [pattern, from ASL, to ASL, time of the take-off, seconds it takes, metres it rises], see
*   storm_fx_avifauna_fnc_takeOff.
* - "startle": whole circles over the area that start and end in the plant. A short flight has a small circle.
* - Every other pattern goes from one place to the other in an arc to one side, with small turns, up and down again.
* - The birds of a flock follow this path, see storm_fx_avifauna_fnc_getBirdPosition. So nothing on it is faster or steeper
*   than a crow flies: it climbs and sinks without a jolt, and the turns and circles follow the length of the way.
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

// how much of its height it has: up after the take-off and down before the landing, both gently
private _elapsed = _time - _timeStart;
private _ramp = (_rise / CLIMB) max 1;
private _up = (_elapsed / _ramp) min 1;
private _down = ((_duration - _elapsed) / _ramp) min 1;
private _height = _rise * (_up * _up * (3 - 2 * _up)) * (_down * _down * (3 - 2 * _down));

private _point = [];
if ( _pattern isEqualTo "startle" ) then {
    // whole circles, so that it comes back to its plant the way it left it
    private _circle = CIRCLE_MIN + (_seed random (CIRCLE_MAX - CIRCLE_MIN));
    private _circles = (ceil (CIRCLE_SPEED * _duration / (2 * pi * _circle))) max 1;
    private _radius = CIRCLE_SPEED * _duration / (2 * pi * _circles) * _bow;
    private _heading = (_seed + 1) random 360;
    private _angle = _heading + 180 + _side * 360 * _circles * _progress;
    _point = _from vectorAdd [
        _radius * (sin _heading + sin _angle),
        _radius * (cos _heading + cos _angle),
        _height
    ];
} else {
    private _line = _to vectorDiff _from;
    private _length = vectorMagnitude [_line select 0, _line select 1, 0];
    private _across = [(_line select 1) / (_length max 1), -(_line select 0) / (_length max 1), 0];
    private _offset = _side * ((ARC_SHARE * _length) min ARC_MAX) * _bow
        + (TURNS min (TURN_SHARE * _length)) * _bow * sin (360 * ((round (_length / TURN_LENGTH)) max 1) * _progress + _seed);
    _point = (_from vectorAdd (_line vectorMultiply _progress)) vectorAdd (_across vectorMultiply _offset) vectorAdd [0, 0, _height];
};

// over a hill the flock follows the ground, over the sea the water
private _low = (CLIMB * (_elapsed min (_duration - _elapsed))) min CLEARANCE;
_point set [2, (_point select 2) max (((getTerrainHeightASL _point) max 0) + _low)];
_point
