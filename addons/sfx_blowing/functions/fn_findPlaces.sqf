#include "..\script_component.hpp"

// parts of the way where the height of the ground is checked
#define PARTS 8
// metres that a bump may stick out of the way, or a dip lie below it
#define BUMP 0.3
// metres that the way may fall per metre
#define MAX_FALL 0.25
// metres that it may rise per metre: all bursts blow up a slope of the first, none up one of the second. Steep uphill looks wrong (Zorn, 2026-12-30)
#define RISE_ALL 0.05
#define RISE_NONE 0.12
// metres above the way for the line that looks for walls: above the bumps
#define LINE_HEIGHT 0.5
// seconds, streaks with a shorter life are only a flicker
#define MIN_LIFE 1.5
// metres above the ground without a roof
#define ROOF 20
// tries per spot
#define TRIES 8
// tries of one call for all spots together. Where hardly any place is free, a group fills more slowly, and the server doesn't stutter
#define TRIES_ALL 30

/*
* Author: Zorn
* Server: looks for spots for streaks that lie along the wind and stay close to the ground. The way downwind has to be even, not steep
* uphill, without a roof above its start and without a wall. Each spot says how much the ground rises on the way, and how long a streak can
* live until a bump, a hollow or a wall is in it.
*
* Notes:
* - The place for core_placement is not the start of the way, but where its streaks are after windTime: that is what has to be near a
*   player. The clients get the start, see getList in XEH_preInit.sqf.
* - The direction of the wind stays on the server, for isValid.
*
* Arguments:
* 0: Position ATL <ARRAY>
* 1: Largest distance to it in metres <NUMBER>
* 2: How many at most, and never more than TRIES_ALL <NUMBER>
* 3: Request, the keys from "preset" on are used, see storm_sfx_blowing_fnc_getRequest <HASHMAP>
*
* Return Value:
* [place ASL, [spot, direction of the wind]] for each. Spot: [start ASL, effect preset, metres the way rises per metre, upright vector of
* the ground, seconds] <ARRAY>
*
* Example:
* [getPosATL player, 20, 3, [[player]] call storm_sfx_blowing_fnc_getRequest] call storm_sfx_blowing_fnc_findPlaces
*
* Public: No
*/

params ["_center", "_radius", "_count", "_request"];

// nobody sees them from an aircraft
if ( ((ATLToASL _center) select 2) - ((getTerrainHeightASL _center) max 0) > ALTITUDE_MAX ) exitWith { [] };

private _name = _request get "preset";
private _life = _request get "life";
private _ahead = wind vectorMultiply (_request get "windTime");
private _part = (vectorMagnitude wind) * _life / PARTS;
private _step = wind vectorMultiply (_life / PARTS);
private _found = [];
private _left = TRIES_ALL;

for "_i" from 1 to _count do {
    if ( _left <= 0 ) then { break };
    private _height = (_request get "height") + random (_request get "placeHeight");
    // once for all tries, or one of them would nearly always be lucky
    private _maxRise = RISE_ALL + random (RISE_NONE - RISE_ALL);

    for "_try" from 1 to (TRIES min _left) do {
        _left = _left - 1;
        // the square root spreads them evenly over the area
        private _place = _center getPos [_radius * sqrt random 1, random 360];
        private _start = _place vectorDiff _ahead;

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

        _place set [2, (getTerrainHeightASL _place) max 0];
        _found pushBack [_place, [[_start, _name, _rise / (_part max 0.01), surfaceNormal _start, _seconds], windDir]];
        break;
    };
};

_found
