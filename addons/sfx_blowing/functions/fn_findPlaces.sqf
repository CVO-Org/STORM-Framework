#include "..\script_component.hpp"

// metres that the way of streaks may rise per metre: all bursts blow up a slope of the first, none up one of the second. Steep uphill looks
// wrong (Zorn, 2026-12-30)
#define RISE_ALL 0.05
#define RISE_NONE 0.12
// tries per spot
#define TRIES 8
// tries of one call for all spots together. Where hardly any place is free, a group fills more slowly, and the server doesn't stutter
#define TRIES_ALL 30

/*
* Author: Zorn
* Server: looks for spots for streamers or plumes. The way downwind has to be free: no roof above its start and no wall. Streaks also need even
* ground, see storm_sfx_blowing_fnc_findWay. A plume flies above the bumps, and only ground that is as steep as a wall stops it.
*
* Notes:
* - The place for core_placement is not the start of the way, but where its streaks or its cloud are after windTime: that is what has to
*   be near a player. The clients get the start, see getList in XEH_preInit.sqf.
* - The direction of the wind stays on the server, for isValid.
* - The kind of a plume is picked by its share, once for all tries of a spot. So near houses there are not more of the kind that flies above
*   them.
*
* Arguments:
* 0: Position ATL <ARRAY>
* 1: Largest distance to it in metres <NUMBER>
* 2: How many at most, and never more than TRIES_ALL <NUMBER>
* 3: Request, the keys from "preset" on are used, see storm_sfx_blowing_fnc_getRequest <HASHMAP>
*
* Return Value:
* [place ASL, [spot, direction of the wind]] for each <ARRAY>
* Spot of the streamers: [start ASL, effect preset, metres the way rises per metre, upright vector of the ground, seconds]
* Spot of a plume: [start ASL, effect preset, kind of cloud]
*
* Example:
* [getPosATL player, 20, 3, [[player], "blowing"] call storm_sfx_blowing_fnc_getRequest] call storm_sfx_blowing_fnc_findPlaces
*
* Public: No
*/

params ["_center", "_radius", "_count", "_request"];

// nobody sees them from an aircraft
if ( ((ATLToASL _center) select 2) - ((getTerrainHeightASL _center) max 0) > ALTITUDE_MAX ) exitWith { [] };

private _name = _request get "preset";
private _isPlume = (_request get "effect") == EFFECT_PLUMES;
private _ahead = wind vectorMultiply (_request get "windTime");
private _found = [];
private _left = TRIES_ALL;

for "_i" from 1 to _count do {
    if ( _left <= 0 ) then { break };
    // once for all tries, or one of them would nearly always be lucky
    (selectRandomWeighted (_request get "kinds")) params ["_kind", "_values"];
    private _height = (_values get "height") + random (_values get "placeheight");
    private _maxRise = RISE_ALL + random (RISE_NONE - RISE_ALL);
    private _reach = _radius min (_values get "radius");

    for "_try" from 1 to (TRIES min _left) do {
        _left = _left - 1;
        // the square root spreads them evenly over the area
        private _place = _center getPos [_reach * sqrt random 1, random 360];
        private _start = _place vectorDiff _ahead;

        private _spot = [];
        if ( _isPlume ) then {
            _start set [2, ((getTerrainHeightASL _start) max 0) + _height];
            if ( ([_start, 0, wind, MIN_TIME] call FUNC(getFreeTime)) >= MIN_TIME ) then { _spot = [_start, _name, _kind] };
        } else {
            private _way = [_start, _height, _request get "life", _maxRise] call FUNC(findWay);
            if ( _way isNotEqualTo [] ) then { _spot = [_way select 0, _name] + (_way select [1, 3]) };
        };
        if ( _spot isEqualTo [] ) then { continue };

        _place set [2, (getTerrainHeightASL _place) max 0];
        _found pushBack [_place, [_spot, windDir]];
        break;
    };
};

_found
