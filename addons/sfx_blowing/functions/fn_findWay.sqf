#include "..\script_component.hpp"

// parts of the way where the height of the ground is checked
#define PARTS 8
// metres that a bump may stick out of the way, or a dip lie below it
#define BUMP 0.3
// metres that the way may fall per metre
#define MAX_FALL 0.25
// metres above the way for the line that looks for walls: above the bumps
#define LINE_HEIGHT 0.5

/*
* Author: Zorn
* Server: looks for the way of streaks that lie along the wind and stay close to the ground. It has to be even, not steep uphill,
* without a roof above its start and without a wall. Says how much the ground rises on the way, and how long a streak can live until a bump,
* a hollow or a wall is in it.
*
* Arguments:
* 0: Start, its height doesn't matter <ARRAY>
* 1: Metres above the ground <NUMBER>
* 2: Longest life of a streak in seconds <NUMBER>
* 3: Metres that the way may rise per metre <NUMBER>
*
* Return Value:
* [start ASL, metres the way rises per metre, upright vector of the ground, seconds]. Empty if there is no way for at least
* MIN_TIME seconds <ARRAY>
*
* Example:
* [getPosASL player, 0.1, 5, 0.05] call storm_sfx_blowing_fnc_findWay
*
* Public: No
*/

params ["_start", "_height", "_life", "_maxRise"];

private _partTime = _life / PARTS;
private _part = (vectorMagnitude wind) * _partTime;
private _step = wind vectorMultiply _partTime;

private _grounds = [];
for "_i" from 0 to PARTS do { _grounds pushBack [_i, (getTerrainHeightASL (_start vectorAdd (_step vectorMultiply _i))) max 0] };
private _ground = _grounds select 0 select 1;

// the longest way that is even enough
private _parts = PARTS;
private _rise = 0;
while { _parts * _partTime >= MIN_TIME } do {
    _rise = ((_grounds select _parts select 1) - _ground) / _parts;
    if ( _rise <= _maxRise * _part && { _rise >= - MAX_FALL * _part } && { (_grounds select [1, _parts]) findIf { abs ((_x select 1) - _ground - _rise * (_x select 0)) > BUMP } < 0 } ) then { break };
    _parts = _parts - 1;
};
private _seconds = _parts * _partTime;
if ( _seconds < MIN_TIME ) exitWith { [] };

_start = [_start select 0, _start select 1, _ground + _height];
_seconds = [_start, LINE_HEIGHT, wind vectorAdd [0, 0, _rise / _partTime], _seconds] call FUNC(getFreeTime);
if ( _seconds < MIN_TIME ) exitWith { [] };

[_start, _rise / (_part max 0.01), surfaceNormal _start, _seconds]
