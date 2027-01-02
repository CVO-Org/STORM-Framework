#include "..\script_component.hpp"

// metres around the player. Closer ones would be in the same room, and further away nobody sees them through a window
#define DISTANCE_MIN 3
#define DISTANCE_MAX 24
// metres below the feet of the player where the lowest ones start, for the view out of a window upstairs
#define BELOW 3
// metres above the place without a roof
#define ROOF 40
#define TRIES 8
// metres towards the player without a wall, because the particles start around the place. See CfgCloudlets_Inside.hpp of presets
#define MARGIN 2

/*
* Author: Zorn
* Returns a random place for falling or flying particles while the player is in a building: under the open sky, and without
* anything in the way until they are on the ground. So they are visible through windows and doors, but not in the room.
*
* Notes:
* - The way is as long as the wind can take a particle in its life. See CfgCloudlets_Inside.hpp of presets.
* - Heights count from the ground, or from the floor of the player if that is higher.
*
* Arguments:
* 0: Player, ASL <ARRAY>
* 1: Effect preset <HASHMAP>
*
* Return Value:
* Place, ASL. Empty if nothing is free <ARRAY>
*
* Example:
* [getPosASL player, _preset] call storm_core_particle_fnc_findPlaceOutside
*
* Public: No
*/

params ["_center", "_preset"];

private _cloudlet = configFile >> "CfgCloudlets" >> _preset get "cloudletinside";
private _way = [wind vectorMultiply getNumber (_cloudlet >> "lifeTime"), [0, 0, 0]] select (getText (_cloudlet >> "ignoreWind") == "true");
private _height = (_preset get "height") max 0;
private _place = [];

for "_i" from 1 to TRIES do {
    // half of the way behind it and half in front of it, so the particles pass the player's surroundings
    private _distance = sqrt (DISTANCE_MIN ^ 2 + random (DISTANCE_MAX ^ 2 - DISTANCE_MIN ^ 2));
    private _direction = random 360;
    private _start = _center vectorAdd [_distance * sin _direction, _distance * cos _direction, 0] vectorDiff (_way vectorMultiply 0.5);
    private _end = _start vectorAdd _way;

    private _floor = (getTerrainHeightASL _start) max 0 max ((_center select 2) - BELOW);
    _start set [2, _floor + 0.3 + random _height];
    _end set [2, ((getTerrainHeightASL _end) max 0) + 0.3];

    if !( [_start, _start vectorAdd [0, 0, ROOF]] call FUNC(isFree) ) then { continue };
    if !( [_start, _end] call FUNC(isFree) ) then { continue };
    private _inwards = _start vectorFromTo [_center select 0, _center select 1, _start select 2];
    if !( [_start, _start vectorAdd (_inwards vectorMultiply MARGIN)] call FUNC(isFree) ) then { continue };

    _place = _start;
    break;
};

_place
