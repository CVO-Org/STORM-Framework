#include "..\script_component.hpp"

// m/s^2, only with drag. Without it, "ABOVE" flies in a straight line
#define GRAVITY_AIR 9.81
// seconds, longer than any flight. The search for the time of the impact halves it this many times
#define TIME_LONGEST 120
#define SEARCH_STEPS 20

// "WIND": the wind carries things, so they fall slower than normal (m/s^2)
#define GRAVITY_WIND 4
// most degrees from the direction of the wind
#define SPREAD 15
// m/s below which the wind has no direction
#define WIND_CALM 0.5
// metres above the ground where the search for the surface starts
#define SKY 200

/*
* Author: Zorn
* Calculates where a flight has to start, and how fast, to come down at a position. Something can still be in the way, see
* storm_sfx_debris_fnc_traceFlight.
*
* Arguments:
* 0: Values of the effect preset <HASHMAP>
* 1: Position ASL <ARRAY>
* 2: The way that all objects have in common <ARRAY> (default: that of the storm, see storm_sfx_debris_fnc_getAxis)
*
* Return Value:
* Flight with "start", "velocity", "gravity" and "drag" <HASHMAP>
*
* Example:
* [_values, getPosASL player] call storm_sfx_debris_fnc_aimFlight
*
* Public: No
*/

params ["_values", "_target", ["_axis", [] call FUNC(getAxis)]];

// each one has its own way if they come from everywhere, or with the wind
private _spread = _values get "spread";
if ( _spread >= 180 || { (_values get "direction") == "WIND" } ) then { _axis = [random 360, random 1, random 1, random 1] };
_axis params ["_heading", "_tiltPart", "_speedPart", "_heightPart"];

private _speed = ((_values get "speed") max 1) * (0.85 + 0.3 * _speedPart);
private _height = (_values get "height") * (0.8 + 0.4 * _heightPart);

if ( (_values get "direction") != "WIND" ) exitWith {
    private _direction = _heading - _spread + random (2 * _spread);
    (_values get "tilt") params ["_tiltMin", "_tiltMax"];
    private _tilt = _tiltMin + (_tiltMax - _tiltMin) * _tiltPart;
    private _drag = _values get "drag";
    private _flight = createHashMapFromArray [
        ["start", [0, 0, 0]],
        ["velocity", [-_speed * sin _tilt * sin _direction, -_speed * sin _tilt * cos _direction, -_speed * cos _tilt]],
        ["gravity", [0, GRAVITY_AIR] select (_drag > 0)],
        ["drag", _drag]
    ];

    // The time it needs to come down by the height. It only ever goes down, so halving finds it, also with drag
    private _early = 0;
    private _late = TIME_LONGEST;
    for "_i" from 1 to SEARCH_STEPS do {
        private _middle = (_early + _late) / 2;
        if ( ([_flight, _middle] call FUNC(getPoint)) select 2 > -_height ) then { _early = _middle } else { _late = _middle };
    };
    _flight set ["start", _target vectorDiff ([_flight, _late] call FUNC(getPoint))];
    _flight
};

wind params ["_windX", "_windY"];
private _direction = if ( vectorMagnitude [_windX, _windY, 0] < WIND_CALM ) then { random 360 } else { _windX atan2 _windY };
_direction = _direction - SPREAD + random (2 * SPREAD);

private _distance = ((_values get "flightdistance") max 1) * (0.7 + random 0.6);
private _start = _target vectorAdd [-_distance * sin _direction, -_distance * cos _direction, 0];

// above everything that stands there, so nothing starts inside a house
_start params ["_startX", "_startY"];
private _ground = (getTerrainHeightASL _start) max 0;
private _surface = ([[_startX, _startY, _ground + SKY], [_startX, _startY, _ground - 1]] call FUNC(traceLine)) param [0, [0, 0, _ground]];
_start set [2, ((_target select 2) max (_surface select 2)) + _height];

private _time = _distance / _speed;
private _climb = GRAVITY_WIND * _time / 2 - ((_start select 2) - (_target select 2)) / _time;

createHashMapFromArray [
    ["start", _start],
    ["velocity", [_speed * sin _direction, _speed * cos _direction, _climb]],
    ["gravity", GRAVITY_WIND],
    ["drag", 0]
]
