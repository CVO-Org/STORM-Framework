#include "..\script_component.hpp"

// seconds that the way downwind has to be free
#define FREE_TIME 1.5
// metres that the ground may rise or fall on this way. Particles can't follow a slope
#define MAX_STEP 1.6
// metres above the ground without a roof
#define ROOF 20
#define TRIES 5

/*
* Author: Zorn
* Returns a random place for a band or group of particles: above the ground, outside of buildings, and without a wall or a
* steep slope on the way downwind.
*
* Arguments:
* 0: Centre, ASL <ARRAY>
* 1: Effect preset <HASHMAP>
*
* Return Value:
* Place, ASL. Far below the ground if nothing is free <ARRAY>
*
* Example:
* [getPosASL player, _preset] call storm_core_particle_fnc_findPlace
*
* Public: No
*/

params ["_center", "_preset"];

// smaller in dense fog, see storm_core_particle_fnc_update
private _radius = _preset getOrDefault ["reach", _preset get "placeradius"];
private _height = (_preset get "height") + random (_preset get "placeheight");
private _way = wind vectorMultiply FREE_TIME;
private _place = [_center select 0, _center select 1, -1000];

for "_i" from 1 to TRIES do {
    private _distance = _radius * sqrt random 1;
    private _direction = random 360;
    private _start = _center vectorAdd [_distance * sin _direction, _distance * cos _direction, 0];
    private _end = _start vectorAdd _way;

    private _ground = (getTerrainHeightASL _start) max 0;
    private _step = ((getTerrainHeightASL _end) max 0) - _ground;
    if ( abs _step > MAX_STEP ) then { continue };

    // the same error at the start and at the end of the way
    _start set [2, _ground + _height + _step / 2];
    _end set [2, _start select 2];

    if ( lineIntersectsSurfaces [_start, _start vectorAdd [0, 0, ROOF]] isNotEqualTo [] ) then { continue };
    if ( lineIntersectsSurfaces [_start, _end] isNotEqualTo [] ) then { continue };

    _place = _start;
    break;
};

_place
