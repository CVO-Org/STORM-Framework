#include "..\script_component.hpp"

// metres. Smaller objects also count as a house for the game, for example lamps and benches
#define SIZE_MIN 3
// only the closest buildings
#define BUILDINGS_MAX 10
// metres above the lowest point of the building, or half its height if that is lower
#define HEIGHT 3

/*
* Author: Zorn
* Looks for a building nearby and returns one of the two corners where the wind has to go around it.
*
* Notes:
* - Seen in the direction of the wind, these are the outermost corners on the left and on the right.
* - Also finds buildings that were placed in the editor.
*
* Arguments:
* 0: Object to look around <OBJECT>
* 1: Radius in metres <NUMBER>
*
* Return Value:
* Position ASL, empty if there is no building <ARRAY>
*
* Example:
* [player, 75] call storm_core_sound_fnc_getCorner
*
* Public: No
*/

params ["_object", "_radius"];

private _buildings = nearestObjects [_object, ["House"], _radius] select {
    (0 boundingBoxReal _x) params ["_min", "_max"];
    selectMin (_max vectorDiff _min) >= SIZE_MIN && { !isObjectHidden _x }
};
if ( _buildings isEqualTo [] ) exitWith { [] };

private _building = selectRandom (_buildings select [0, BUILDINGS_MAX]);
(0 boundingBoxReal _building) params ["_min", "_max"];
_min params ["_minX", "_minY", "_minZ"];
_max params ["_maxX", "_maxY", "_maxZ"];

private _z = _minZ + (HEIGHT min ((_maxZ - _minZ) / 2));
private _across = [-(wind select 1), wind select 0, 0];

private _corners = [ [_minX, _minY, _z], [_minX, _maxY, _z], [_maxX, _minY, _z], [_maxX, _maxY, _z] ] apply {
    private _corner = _building modelToWorldWorld _x;
    [_corner vectorDotProduct _across, _corner]
};
_corners sort true;

(selectRandom [_corners select 0, _corners select 3]) select 1
