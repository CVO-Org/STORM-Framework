#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: finds everything an impact harms and sends each object its damage, to the machine where it is local. So it counts once.
* Does nothing with a preset without damage, or if the setting is at 0 %.
*
* Notes:
* - An object that falls down from a wall also harms those standing below: the distance counts from the line down to the ground.
* - Only units on foot and vehicles. The crew is safe as long as the vehicle isn't destroyed. Buildings, mines and explosives
*   are never touched.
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
if ( _types isEqualTo [] || { _radius <= 0 } ) exitWith {};

private _top = (_impact select 2) max _bottom;
private _halfHeight = (_top - _bottom) / 2;
private _objects = (ASLToAGL [_posX, _posY, _bottom + _halfHeight]) nearEntities [_types, _radius + _halfHeight];

{
    // units and vehicles that a mission keeps for later
    if ( isObjectHidden _x ) then { continue };

    private _isUnit = _x isKindOf "CAManBase";
    if ( _isUnit && { !([_x] call FUNC(isTarget)) } ) then { continue };

    private _position = getPosASL _x;
    private _nearest = [_posX, _posY, ((_position select 2) max _bottom) min _top];
    private _part = 1 - (_position vectorDistance _nearest) / _radius;
    if ( _part <= 0 ) then { continue };

    [QGVAR(damage), [_x, _part * ([_damageVehicle, _damageUnit] select _isUnit)], _x] call CBA_fnc_targetEvent;
} forEach _objects;
