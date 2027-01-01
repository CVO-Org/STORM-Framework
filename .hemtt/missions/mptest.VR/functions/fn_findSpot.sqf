/*
* Author: Zorn
* Finds a safe place for a player: on land, not in an object and not on a steep slope.
*
* Arguments:
* 0: Center <ARRAY>
* 1: Radius in metres <NUMBER>
*
* Return Value:
* Position ATL on the ground, [] if there is none <ARRAY>
*
* Example:
* [getPosATL player, 100] call mptest_fnc_findSpot;
*
* Public: No
*/

params ["_center", "_radius"];

private _spot = [];
{
    // metres to the next object, less where they are dense. Without a place the function returns the default, far outside of the radius
    private _found = [_center, 0, _radius, _x, 0, 0.3, 0, [], [[-9999, -9999], [-9999, -9999]]] call BIS_fnc_findSafePos;
    if ( _found distance2D _center <= _radius && { !surfaceIsWater _found } ) exitWith { _spot = [_found select 0, _found select 1, 0] };
} forEach [5, 3];

_spot
