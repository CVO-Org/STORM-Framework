#include "..\script_component.hpp"

// parts of the way where the height of the ground is checked
#define PARTS 8
// metres that a bump may stick out of the way, or a dip lie below it
#define BUMP 0.3
// metres that the way may fall per metre
#define MAX_FALL 0.25
// metres that it may rise per metre: all gusts blow up a slope of the first, none up one of the second. Steep uphill looks wrong (Zorn, 2026-12-30)
#define RISE_ALL 0.05
#define RISE_NONE 0.12
// metres above the way for the line that looks for walls: above the bumps
#define LINE_HEIGHT 0.5
// seconds, streaks with a shorter life are only a flicker
#define MIN_LIFE 1.5
// metres above the ground without a roof
#define ROOF 20
#define TRIES 8

/*
* Author: Zorn
* Returns a random place for streaks that lie along the wind and stay close to the ground, and the way from there: how much the ground
* rises, and how long a streak can live until a bump, a hollow or a wall is in its way.
*
* Arguments:
* 0: Centre, ASL <ARRAY>
* 1: Effect preset <HASHMAP>
* 2: Longest life of a streak in seconds <NUMBER>
*
* Return Value:
* [place, ASL, far below the ground if nothing is free; metres the way rises per metre; upright vector of the ground; seconds] <ARRAY>
*
* Example:
* [getPosASL player, _preset, 5.3] call storm_fx_particle_fnc_findWay
*
* Public: No
*/

params ["_center", "_preset", "_life"];

// smaller in dense fog, see storm_fx_particle_fnc_update
private _radius = _preset getOrDefault ["reach", _preset get "placeradius"];
private _height = (_preset get "height") + random (_preset get "placeheight");
private _speed = vectorMagnitude wind;
private _part = _speed * _life / PARTS;
private _step = wind vectorMultiply (_life / PARTS);
private _way = [[_center select 0, _center select 1, -1000], 0, [0, 0, 1], _life];

// once for all tries, or one of them would nearly always be lucky
private _maxRise = RISE_ALL + random (RISE_NONE - RISE_ALL);

for "_i" from 1 to TRIES do {
    private _distance = _radius * sqrt random 1;
    private _direction = random 360;
    private _start = _center vectorAdd [_distance * sin _direction, _distance * cos _direction, 0];

    private _grounds = [];
    for "_j" from 0 to PARTS do { _grounds pushBack [_j, (getTerrainHeightASL (_start vectorAdd (_step vectorMultiply _j))) max 0] };
    private _ground = _grounds select 0 select 1;

    // the longest way that is even enough
    private _parts = PARTS;
    private _rise = 0;
    while { _parts * _life / PARTS >= MIN_LIFE } do {
        _rise = ((_grounds select _parts select 1) - _ground) / _parts;
        if ( _rise <= _maxRise * _part && { _rise >= - MAX_FALL * _part } && { (_grounds select [1, _parts]) findIf { abs ((_x select 1) - _ground - _rise * (_x select 0)) > BUMP } < 0 } ) then { break };
        _parts = _parts - 1;
    };
    private _seconds = _parts * _life / PARTS;
    if ( _seconds < MIN_LIFE ) then { continue };

    _start set [2, _ground + _height];
    if ( lineIntersectsSurfaces [_start, _start vectorAdd [0, 0, ROOF]] isNotEqualTo [] ) then { continue };

    private _from = _start vectorAdd [0, 0, LINE_HEIGHT];
    private _to = _from vectorAdd (_step vectorMultiply _parts) vectorAdd [0, 0, _rise * _parts];
    private _hits = lineIntersectsSurfaces [_from, _to];
    if ( _hits isNotEqualTo [] ) then { _seconds = _seconds * (_from distance (_hits select 0 select 0)) / (_from distance _to) };
    if ( _seconds < MIN_LIFE ) then { continue };

    _way = [_start, _rise / (_part max 0.01), surfaceNormal _start, _seconds];
    break;
};

_way
