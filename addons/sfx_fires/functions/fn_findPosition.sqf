#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: looks for a place for a new fire around a unit: on land, and far enough from every player. A fire in a
* plant is in the crown of a tree or in a bush, and a flat one where grass grows.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Units that no fire may be close to <ARRAY>
* 2: Smallest distance to them in metres <NUMBER>
* 3: Largest distance to the unit in metres <NUMBER>
* 4: FIRE_LOW, FIRE_HIGH or FIRE_TREE. The last one also finds bushes <NUMBER>
*
* Return Value:
* [position ASL, kind of fire], empty if there was none <ARRAY>
*
* Example:
* [player, allPlayers, 50, 300, 0] call storm_sfx_fires_fnc_findPosition
*
* Public: No
*/

params ["_unit", "_targets", "_distanceMin", "_radius", "_kind"];

private _result = [];
for "_i" from 1 to 10 do {
    // the square root spreads them evenly over the area
    private _distance = sqrt (linearConversion [0, 1, random 1, _distanceMin ^ 2, _radius ^ 2]);
    private _position = _unit getPos [_distance, random 360];
    if ( surfaceIsWater _position ) then { continue };

    private _plant = objNull;
    if ( _kind isEqualTo FIRE_TREE ) then {
        private _plants = nearestTerrainObjects [_position, ["TREE", "SMALL TREE", "BUSH"], PLANT_RADIUS, false, true] select { damage _x < 1 && { !isObjectHidden _x } };
        if ( _plants isEqualTo [] ) then { continue };
        _plant = selectRandom _plants;
        _position = getPosASL _plant;
    };
    // the plant may be further away than the random place
    if ( _unit distance2D _position > _radius || { _targets findIf { _x distance2D _position < _distanceMin } >= 0 } ) then { continue };

    if ( !isNull _plant ) then {
        (0 boundingBoxReal _plant) params ["_min", "_max"];
        private _height = (_max select 2) - (_min select 2);
        private _isTree = _height >= TREE_HEIGHT;
        // the middle of the crown, or of the bush
        private _middle = (_min vectorAdd _max) vectorMultiply 0.5;
        if ( _isTree ) then { _middle set [2, (_min select 2) + 0.6 * _height] };
        _result = [_plant modelToWorldVisualWorld _middle, [FIRE_BUSH, FIRE_TREE] select _isTree];
        break;
    };

    // a flat fire needs something that burns: no road, and a ground where grass grows
    if ( _kind isEqualTo FIRE_LOW && {
        isOnRoad _position
        || { getText (configFile >> "CfgSurfaces" >> ((surfaceType _position) select [1]) >> "character") in ["", "Empty"] }
    } ) then { continue };
    _result = [[_position select 0, _position select 1, getTerrainHeightASL _position], _kind];
    break;
};
_result
