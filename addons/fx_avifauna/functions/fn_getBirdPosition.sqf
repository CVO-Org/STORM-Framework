#include "..\script_component.hpp"

// Seconds after the take-off and before the landing in which a bird moves away from the path of its flock and back to it
#define SPREAD_TIME 2.5
// How often a bird goes from one side of the path to the other, per second, at least and at most
#define WOBBLE_MIN 0.05
#define WOBBLE_MAX 0.12

/*
* Author: Zorn
* Returns where one bird of a flock is at a time, and whether it flies. The flock is strung out along its path: every bird
* takes off a bit later than the one before and lands a bit later. On the way it is some metres beside the path, on a side
* that changes slowly. Every machine gets the same place, because it only depends on the flight, the seed and the time.
*
* Notes:
* - A flock that takes off from a plant: a bird that is not on its way yet is where the flight starts.
* - A flock that is sent somewhere else while it flies has no plant to start from: its birds are around the start from the
*   first moment.
*
* Arguments:
* 0: Position ASL where the flock sits, or will sit after its flight <ARRAY>
* 1: Flight, see storm_fx_avifauna_fnc_takeOff <ARRAY>
* 2: Seed of the flock <NUMBER>
* 3: Number of the bird in its flock, from 0 <NUMBER>
* 4: How the flock is strung out: seconds between two birds, metres beside the path at least and at most, and whether it
*    takes off from a plant <ARRAY>
* 5: Time <NUMBER> (default: CBA_missionTime)
*
* Return Value:
* [position ASL, -1 before its take-off, 0 while it flies, 1 after its landing] <ARRAY>
*
* Example:
* [_position, _flight, _seed, 3, [0.25, 1, 4, true]] call storm_fx_avifauna_fnc_getBirdPosition
*
* Public: No
*/

params ["_position", "_flight", "_seed", "_index", "_look", ["_time", CBA_missionTime]];
_look params ["_lag", "_spreadMin", "_spreadMax", ["_isPerched", true]];

if ( _flight isEqualTo [] ) exitWith { [_position, 1] };
_flight params ["", "_from", "_to", "_timeStart", "_duration"];

// the time of the flock at which this bird is where the flock was
private _own = _time - _lag * _index;
private _timeEnd = _timeStart + _duration;
if ( _own >= _timeEnd ) exitWith { [_to, 1] };
private _phase = [0, -1] select (_own < _timeStart);
if ( _phase isEqualTo -1 && { _isPerched } ) exitWith { [_from, -1] };

private _point = [_position, _flight, _seed, _own] call FUNC(getPosition);

// beside the path. Nothing of it in the plant it comes from or goes to
private _share = ((_timeEnd - _own) / SPREAD_TIME) min 1;
if ( _isPerched ) then { _share = _share min ((_own - _timeStart) / SPREAD_TIME) };
private _key = _seed + 13 * (_index + 1);
private _radius = (_spreadMin + (_key random (_spreadMax - _spreadMin))) * _share;
private _angle = 360 * (WOBBLE_MIN + ((_key + 1) random (WOBBLE_MAX - WOBBLE_MIN))) * _own + ((_key + 2) random 360);

[
    _point vectorAdd [_radius * sin _angle, _radius * cos (0.8 * _angle), 0.4 * _radius * sin (1.3 * _angle)],
    _phase
]
