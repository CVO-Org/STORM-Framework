#include "..\script_component.hpp"

// metres from the middle of a large building to its walls
#define BUILDING_SIZE 40
// a building that doesn't collapse at once never gets more damage than this
#define BUILDING_MAX 0.9

/*
* Author: Zorn
* Server: finds everything an impact harms and sends each object its damage, to the machine where it is local. So it counts once.
* Does nothing with a preset without damage, or if the setting is at 0 %.
*
* Notes:
* - An object that falls down from a wall also harms those standing below: the distance counts from the line down to the ground.
* - Only units on foot and vehicles. The crew is safe as long as the vehicle isn't destroyed. Mines and explosives are
*   never touched.
* - Buildings only with "damageBuilding". For them the distance counts from the nearest wall. Whoever is inside one that collapses isn't
*   protected by its roof.
*
* Arguments:
* 0: Position ASL of the impact <ARRAY>
* 1: Position ASL where the object stays <ARRAY>
* 2: Values of the effect preset <HASHMAP>
*
* Return Value:
* None
*
* Example:
* [getPosASL player, getPosASL player, _values] call storm_sfx_debris_fnc_damageArea
*
* Public: No
*/

params ["_impact", "_rest", "_values"];
_rest params ["_posX", "_posY", "_bottom"];

private _radius = _values get "damageradius";
private _damageUnit = (_values get "damage") * SET(damage);
private _damageVehicle = (_values get "damagevehicle") * SET(damage);

private _types = [];
if ( _damageUnit > 0 )    then { _types pushBack "CAManBase" };
if ( _damageVehicle > 0 ) then { _types append ["LandVehicle", "Air", "Ship"] };
private _damageBuilding = (_values get "damagebuilding") * SET(damage);
if ( (_types isEqualTo [] && { _damageBuilding <= 0 }) || { _radius <= 0 } ) exitWith {};

private _top = (_impact select 2) max _bottom;
private _halfHeight = (_top - _bottom) / 2;

// metres from a point ASL to the box around a building, 0 inside
private _fnc_distance = {
    params ["_building", "_point"];
    private _local = _building worldToModel ASLToAGL _point;
    (0 boundingBoxReal _building) params ["_corner", "_opposite"];
    private _nearest = [0, 1, 2] apply { ((_local select _x) max (_corner select _x)) min (_opposite select _x) };
    _local vectorDistance _nearest
};

private _buildings = [];    // [building, new damage]
if ( _damageBuilding > 0 ) then {
    {
        if !( [_x] call FUNC(canCollapse) ) then { continue };
        private _part = 1 - ([_x, _impact] call _fnc_distance) / _radius;
        if ( _part <= 0 ) then { continue };
        private _damage = _part * _damageBuilding;
        _buildings pushBack [_x, if ( _damage >= 1 ) then { 1 } else { (damage _x) max (((damage _x) + _damage) min BUILDING_MAX) }];
    } forEach (nearestObjects [ASLToAGL _impact, ["House"], _radius + BUILDING_SIZE]);
};
private _collapsing = _buildings select { (_x select 1) >= 1 } apply { _x select 0 };

private _objects = if ( _types isEqualTo [] ) then { [] } else { (ASLToAGL [_posX, _posY, _bottom + _halfHeight]) nearEntities [_types, _radius + _halfHeight] };

{
    // units and vehicles that a mission keeps for later
    if ( isObjectHidden _x ) then { continue };

    private _isUnit = _x isKindOf "CAManBase";
    if ( _isUnit && { !([_x] call EFUNC(core_placement,isTarget)) } ) then { continue };

    private _position = getPosASL _x;
    private _nearest = [_posX, _posY, ((_position select 2) max _bottom) min _top];
    private _part = 1 - (_position vectorDistance _nearest) / _radius;
    if ( _part <= 0 ) then { continue };

    private _isBuried = _collapsing findIf { [_x, _position] call _fnc_distance < 0.5 } > -1;
    [QGVAR(damage), [_x, _part * ([_damageVehicle, _damageUnit] select _isUnit), _isBuried], _x] call CBA_fnc_targetEvent;
} forEach _objects;

// last, so everyone inside was found before
{ (_x select 0) setDamage (_x select 1) } forEach _buildings;
