#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns where birds sit in a plant or on an object, and how tall it is, from its bounding box.
*
* Arguments:
* 0: Plant or object <OBJECT>
* 1: Share of its height at which the birds sit, 0 bottom, 1 top <NUMBER> (default: 0.8)
*
* Return Value:
* [position ASL, height in metres] <ARRAY>
*
* Example:
* [cursorObject] call storm_fx_avifauna_fnc_getPerch
*
* Public: No
*/

params ["_object", ["_share", 0.8]];

(0 boundingBoxReal _object) params ["_min", "_max"];
private _height = (_max select 2) - (_min select 2);

private _center = [
    ((_min select 0) + (_max select 0)) / 2,
    ((_min select 1) + (_max select 1)) / 2,
    (_min select 2) + _height * _share
];

[_object modelToWorldWorld _center, _height]
