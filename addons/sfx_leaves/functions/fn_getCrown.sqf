#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns where in a plant the leaves start: the box of its model in CfgStorm_Trees, otherwise the upper part of its
* bounding box, a bit narrower than the whole plant.
*
* Arguments:
* 0: Plant <OBJECT>
*
* Return Value:
* [middle of the crown ASL, half the width, depth and height in metres] <ARRAY>
*
* Example:
* [cursorObject] call storm_sfx_leaves_fnc_getCrown
*
* Public: No
*/

params ["_plant"];

private _config = configFile >> "CfgStorm_Trees";
private _model = ((toLowerANSI ((getModelInfo _plant) select 0)) splitString ".") param [0, ""];
private _class = missionConfigFile >> "CfgStorm_Trees" >> _model;
if ( !isClass _class ) then { _class = _config >> _model };

if ( isArray (_class >> "center") && { isArray (_class >> "size") } ) exitWith {
    [_plant modelToWorldVisualWorld getArray (_class >> "center"), getArray (_class >> "size")]
};

(0 boundingBoxReal _plant) params ["_min", "_max"];
private _height = (_max select 2) - (_min select 2);
private _bottom = (_min select 2) + _height * getNumber (_config >> "crownBottom");
private _top    = (_min select 2) + _height * getNumber (_config >> "crownTop");
private _width  = getNumber (_config >> "crownWidth");

private _center = [
    ((_min select 0) + (_max select 0)) / 2,
    ((_min select 1) + (_max select 1)) / 2,
    (_bottom + _top) / 2
];
private _size = [
    ((_max select 0) - (_min select 0)) / 2 * _width,
    ((_max select 1) - (_min select 1)) / 2 * _width,
    (_top - _bottom) / 2
];

[_plant modelToWorldVisualWorld _center, _size]
