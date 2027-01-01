#include "..\script_component.hpp"

// tries per wanted fire
#define TRIES 10

/*
* Author: Zorn
* Server: looks for places for new fires around a position, on land. A fire in a plant is in the crown of a tree or in a bush, and a
* flat one where grass grows. The kind of each fire is drawn first, and when there is no place for it, this one is missing in the result.
* The next run draws again. So on a ground without plants the fires come more slowly, and in time the other kinds fill up the number.
*
* Arguments:
* 0: Position ATL <ARRAY>
* 1: Largest distance to it in metres <NUMBER>
* 2: How many at most <NUMBER>
* 3: Request, plantShare, largeShare and distanceMin are used, see storm_sfx_fires_fnc_getRequest <HASHMAP>
*
* Return Value:
* [position ASL, FIRE_LOW, FIRE_HIGH, FIRE_TREE or FIRE_BUSH] for each <ARRAY>
*
* Example:
* [getPosATL player, 300, 3, [] call storm_sfx_fires_fnc_getRequest] call storm_sfx_fires_fnc_findPlaces
*
* Public: No
*/

params ["_center", "_radius", "_count", "_request"];

private _distanceMin = _request get "distanceMin";
private _found = [];

for "_i" from 1 to _count do {
    private _kind = FIRE_LOW;
    if ( random 1 < (_request get "largeShare") ) then { _kind = FIRE_HIGH };
    if ( random 1 < (_request get "plantShare") ) then { _kind = FIRE_TREE };

    for "_try" from 1 to TRIES do {
        // the square root spreads them evenly over the area
        private _distance = sqrt (linearConversion [0, 1, random 1, _distanceMin ^ 2, _radius ^ 2]);
        private _position = _center getPos [_distance, random 360];
        if ( surfaceIsWater _position ) then { continue };

        if ( _kind isEqualTo FIRE_TREE ) then {
            private _plants = nearestTerrainObjects [_position, ["TREE", "SMALL TREE", "BUSH"], PLANT_RADIUS, false, true] select { damage _x < 1 && { !isObjectHidden _x } };
            if ( _plants isEqualTo [] ) then { continue };
            private _plant = selectRandom _plants;
            // it may be further away than the random place, or closer
            private _plantDistance = _plant distance2D _center;
            if ( _plantDistance > _radius || { _plantDistance < _distanceMin } ) then { continue };

            (0 boundingBoxReal _plant) params ["_min", "_max"];
            private _height = (_max select 2) - (_min select 2);
            private _isTree = _height >= TREE_HEIGHT;
            // the middle of the crown, or of the bush
            private _middle = (_min vectorAdd _max) vectorMultiply 0.5;
            if ( _isTree ) then { _middle set [2, (_min select 2) + 0.6 * _height] };
            _found pushBack [_plant modelToWorldVisualWorld _middle, [FIRE_BUSH, FIRE_TREE] select _isTree];
            break;
        };

        // a flat fire needs something that burns: no road, and a ground where grass grows
        if ( _kind isEqualTo FIRE_LOW && {
            isOnRoad _position
            || { getText (configFile >> "CfgSurfaces" >> ((surfaceType _position) select [1]) >> "character") in ["", "Empty"] }
        } ) then { continue };
        _found pushBack [[_position select 0, _position select 1, getTerrainHeightASL _position], _kind];
        break;
    };
};

_found
