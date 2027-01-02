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
// A flock that circles over a place: metres of its ring, picked between these two, and metres per second at which it sets
// out for the ring. On the ring it is CIRCLE_SPEED fast
#define RING_MIN 25
#define RING_MAX 45
#define APPROACH_SPEED 11
// No perfect ring: it gets wider and narrower by this share and higher and lower by this many metres, once in this many
// seconds and in 1.43 times as many
#define RING_SWELL 0.15
#define RING_RISE 4
#define RING_WAVE 37

/*
* Author: Zorn
* Returns where a flock is at a time: where it sits, or the point of its flight. Every machine and the server get the same place,
* because it only depends on the flight, the seed of the flock and the time. No path is straight.
*
* Notes:
* - A flight is [pattern, from ASL, to ASL, time of the take-off, seconds it takes, metres it rises], see
*   storm_fx_avifauna_fnc_takeOff.
* - "startle": whole circles over the area that start and end in the plant. A short flight has a small circle.
* - "circle": [pattern, from ASL, centre ASL, time of the take-off, seconds, metres above the centre]. The flock flies to a
*   ring around the centre, meets it along the ring, and stays on it for as long as the flight lasts. From inside the ring it
*   widens its turn until it is on it. See storm_fx_avifauna_fnc_addCircle.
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
if ( _pattern isEqualTo "circle" ) then {
    private _radius = RING_MIN + ((_seed + 4) random (RING_MAX - RING_MIN));
    private _top = (_to select 2) + _rise;
    private _start = _from select 2;
    private _distance = _from distance2D _to;
    private _bearing = _to getDir _from;
    // seconds it needs at least for the height
    private _climb = (abs (_top - _start)) / CLIMB;

    // the way to the ring takes this long, and meets it at this bearing from the centre
    private _approach = 0;
    private _entry = 0;
    if ( _distance > _radius + 1 ) then {
        // from outside: straight to where its way touches the ring, and it is as slow as on the ring when it gets there
        private _way = sqrt (_distance ^ 2 - _radius ^ 2);
        _approach = (2 * _way / (APPROACH_SPEED + CIRCLE_SPEED)) max _climb max 1;
        _entry = _bearing + _side * acos (_radius / _distance);
        if ( _elapsed < _approach ) then {
            private _part = _elapsed / _approach;
            private _first = 2 * _way / _approach - CIRCLE_SPEED;
            // where the height takes longer than the way, it sets out slowly. At the ring it is as fast as on it either way
            private _done = if ( _first > 0 ) then {
                (_first * _elapsed + (CIRCLE_SPEED - _first) * _elapsed ^ 2 / (2 * _approach)) / _way
            } else {
                _part ^ (CIRCLE_SPEED * _approach / _way)
            };
            private _line = [
                (_to select 0) + _radius * sin _entry - (_from select 0),
                (_to select 1) + _radius * cos _entry - (_from select 1)
            ];
            // small turns that are gone where the way starts and where it meets the ring. None on a short way
            private _swing = ([0, TURNS min (TURN_SHARE * _way)] select (_way > TURN_LENGTH / 2)) * (sin (180 * _part)) ^ 2
                * sin (360 * ((round (_way / TURN_LENGTH)) max 1) * _part + _seed);
            _point = [
                (_from select 0) + (_line select 0) * _done + (_line select 1) / _way * _swing,
                (_from select 1) + (_line select 1) * _done - (_line select 0) / _way * _swing,
                _start + (_top - _start) * _part * _part * (3 - 2 * _part)
            ];
        };
    } else {
        // from inside: it turns at once, and the turn gets wider until it is the ring
        _approach = ((abs (_radius - _distance)) / CLIMB) max _climb max 2;
        _entry = _bearing + _side * deg (CIRCLE_SPEED * _approach / _radius);
        if ( _elapsed < _approach ) then {
            private _part = _elapsed / _approach;
            private _ease = _part * _part * (3 - 2 * _part);
            private _angle = _bearing + _side * deg (CIRCLE_SPEED * _elapsed / _radius);
            private _reach = _distance + (_radius - _distance) * _ease;
            _point = [
                (_to select 0) + _reach * sin _angle,
                (_to select 1) + _reach * cos _angle,
                _start + (_top - _start) * _ease
            ];
        };
    };

    if ( _elapsed >= _approach ) then {
        private _ring = _elapsed - _approach;
        private _part = (_ring / RING_WAVE) min 1;
        private _ease = _part * _part * (3 - 2 * _part);
        private _angle = _entry + _side * deg (CIRCLE_SPEED * _ring / _radius);
        private _reach = _radius * (1 + RING_SWELL * _ease * sin (360 * _ring / RING_WAVE));
        _point = [
            (_to select 0) + _reach * sin _angle,
            (_to select 1) + _reach * cos _angle,
            _top + RING_RISE * _ease * sin (360 * _ring / (1.43 * RING_WAVE))
        ];
    };
};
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
};
if ( !(_pattern in ["circle", "startle"]) ) then {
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
