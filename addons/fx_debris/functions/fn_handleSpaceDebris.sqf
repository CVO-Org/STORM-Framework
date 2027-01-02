#include "..\script_component.hpp"

// parts: large ones besides the main part, smaller ones, and those that burn up in the air
#define NUMBER_LARGE 3
#define NUMBER_SMALL 10
#define NUMBER_BURNING 8

// Heavy parts fly further than light ones, so the air slows each one down by a different amount: smallest and largest "drag"
#define DRAG_LARGE [0.08, 0.13]
#define DRAG_SMALL [0.11, 0.22]
#define DRAG_BURNING [0.25, 0.5]

// how much the break-up changes the speed of a part: share along the way, and m/s to the side and up
#define PUSH_ALONG 0.08
#define PUSH_SIDE 14

// seconds until a part has burnt up
#define BURNING_MIN 2.5
#define BURNING_MORE 4

// seconds between the calculation of two parts, so they don't all come in one frame
#define CALCULATION 0.1

/*
* Author: Zorn
* Server: handles the request for space debris. Sends the whole object on its way, calculates the ways of its parts in the
* meantime, and launches them when it breaks up.
*
* Arguments:
* 0: Position, only the place on the map counts <ARRAY>
* 1: The parts do damage <BOOL>
*
* Return Value:
* None
*
* Example:
* [getPosASL player, false] call storm_sfx_debris_fnc_handleSpaceDebris
*
* Public: No
*/

params ["_position", "_isDangerous"];

private _large = [[QGVAR(SpaceDebris_Large), QGVAR(SpaceDebris_Large_Dangerous)] select _isDangerous] call FUNC(getValues);
private _small = [[QGVAR(SpaceDebris), QGVAR(SpaceDebris_Dangerous)] select _isDangerous] call FUNC(getValues);
// these two can't be used in a storm, so getValues would reject them
private _whole = ["CfgStorm_EffectPresets", QGVAR(SpaceDebris_Whole)] call EFUNC(core,loadClass);
private _burning = ["CfgStorm_EffectPresets", QGVAR(SpaceDebris_Burning)] call EFUNC(core,loadClass);

_position = [_position select 0, _position select 1, (getTerrainHeightASL _position) max 0];
private _ways = [_large, _position] call FUNC(findBreakUp);
if ( _ways isEqualTo [] ) exitWith { WARNING_1("Space debris: no free way to %1",_position) };
_ways params ["_approach", "_main"];

private _start = _main get "start";
private _velocity = _main get "velocity";
private _along = vectorNormalized _velocity;
private _side = vectorNormalized (_along vectorCrossProduct [0, 0, 1]);
private _up = _side vectorCrossProduct _along;

// [flight, values] for each part that is ready
private _parts = [[_main, _large]];
private _delay = 0;
{
    _x params ["_number", "_values", "_drag", "_burns"];
    _drag params ["_dragMin", "_dragMax"];
    for "_i" from 1 to _number do {
        private _push = (_along vectorMultiply ((vectorMagnitude _velocity) * PUSH_ALONG * (1 - random 2)))
            vectorAdd (_side vectorMultiply (PUSH_SIDE * (1 - random 2)))
            vectorAdd (_up vectorMultiply (PUSH_SIDE * (1 - random 2)));
        private _flight = createHashMapFromArray [
            ["start", _start],
            ["velocity", _velocity vectorAdd _push],
            ["gravity", _main get "gravity"],
            ["drag", _dragMin + random (_dragMax - _dragMin)]
        ];

        _delay = _delay + CALCULATION;
        [{
            params ["_flight", "_values", "_burns", "_parts"];
            if !( [_flight] call FUNC(traceFlight) ) exitWith {};
            private _time = BURNING_MIN + random BURNING_MORE;
            if ( _burns && { _time < (_flight get "time") } ) then {
                private _end = [_flight, _time] call FUNC(getPoint);
                _flight set ["time", _time];
                _flight set ["impact", _end];
                _flight set ["rest", _end];
                _flight set ["water", false];
                _flight set ["vanishes", true];
            };
            _parts pushBack [_flight, _values];
        }, [_flight, _values, _burns, _parts], _delay] call CBA_fnc_waitAndExecute;
    };
} forEach [
    [NUMBER_LARGE, _large, DRAG_LARGE, false],
    [NUMBER_SMALL, _small, DRAG_SMALL, false],
    [NUMBER_BURNING, _burning, DRAG_BURNING, true]
];

private _time = _approach get "time";
[_approach, _whole, ""] call FUNC(launch);
[FUNC(launchBreakUp), [_parts], _time] call CBA_fnc_waitAndExecute;
