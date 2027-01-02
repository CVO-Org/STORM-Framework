#include "..\script_component.hpp"

// Points per side of the grid that is laid over the map
#define GRID 7
// Metres around a point in which a tall tree is looked for, and how many trees there are looked at
#define RADIUS 75
#define LOOKS 6
// Share of the points on land with a tall tree nearby: at and below the first a terrain gets AMOUNT_MIN, at the second 1
#define SHARE_MIN 0.05
#define SHARE_MAX 0.6
// An estimate is never 0: a terrain that nobody has rated gets a few crows where it has tall trees
#define AMOUNT_MIN 0.2

/*
* Author: Zorn
* Server: estimates how many crows a terrain has that is in no config, from a grid of points over the map: the share of the
* points on land that have a tree near them in which a group of crows would sit. A town or a coast alone doesn't make a desert,
* because only the share over the whole map counts.
*
* Arguments:
* None
*
* Return Value:
* Amount, from AMOUNT_MIN to 1 <NUMBER>
*
* Example:
* [] call storm_fx_avifauna_fnc_estimateTerrain
*
* Public: No
*/

private _heightMin = ([] call FUNC(getConfig)) get "kinds" get "group" get "heightmin";
private _step = worldSize / GRID;

private _land = 0;
private _wooded = 0;
for "_column" from 0 to (GRID - 1) do {
    for "_row" from 0 to (GRID - 1) do {
        private _position = [(_column + 0.5) * _step, (_row + 0.5) * _step, 0];
        if ( surfaceIsWater _position ) then { continue };
        _land = _land + 1;

        private _trees = nearestTerrainObjects [_position, ["TREE"], RADIUS, false, true];
        for "_i" from 1 to (LOOKS min count _trees) do {
            private _tree = _trees deleteAt floor random count _trees;
            (0 boundingBoxReal _tree) params ["_min", "_max"];
            if ( (_max select 2) - (_min select 2) >= _heightMin ) exitWith { _wooded = _wooded + 1 };
        };
    };
};

if ( _land isEqualTo 0 ) exitWith { AMOUNT_MIN };

linearConversion [SHARE_MIN, SHARE_MAX, _wooded / _land, AMOUNT_MIN, 1, true]
