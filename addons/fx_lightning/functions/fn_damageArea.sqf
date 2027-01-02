#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: finds everything a strike harms and sends each object its damage, to the machine where it is local. So it counts once.
* Does nothing with a preset without damage.
*
* Notes:
* - The current goes down to the ground: below a strike in a treetop, the distance counts from the trunk and not from the top.
* - Only units on foot and vehicles. The crew is safe as long as the vehicle isn't destroyed. Buildings, mines and explosives
*   are never touched.
*
* Arguments:
* 0: Position ASL <ARRAY>
* 1: Values of the effect preset <HASHMAP>
*
* Return Value:
* None
*
* Example:
* [getPosASL player, _values] call storm_sfx_lightning_fnc_damageArea
*
* Public: No
*/

params ["_position", "_values"];
_position params ["_posX", "_posY", "_top"];

private _radius = _values get "damageradius";
private _types = [];
if ( (_values get "damage") > 0 )        then { _types pushBack "CAManBase" };
if ( (_values get "damagevehicle") > 0 ) then { _types append ["LandVehicle", "Air", "Ship"] };
if ( _types isEqualTo [] || { _radius <= 0 } ) exitWith {};

private _ground = ((getTerrainHeightASL _position) max 0) min _top;
private _halfHeight = (_top - _ground) / 2;
private _objects = (ASLToAGL [_posX, _posY, _ground + _halfHeight]) nearEntities [_types, _radius + _halfHeight];

{
    // units and vehicles that a mission keeps for later
    if ( isObjectHidden _x ) then { continue };

    private _isUnit = _x isKindOf "CAManBase";
    if ( _isUnit && { !([_x] call EFUNC(core_placement,isTarget)) } ) then { continue };

    private _objectPosition = getPosASL _x;
    private _nearest = [_posX, _posY, ((_objectPosition select 2) max _ground) min _top];
    private _part = 1 - (_objectPosition vectorDistance _nearest) / _radius;
    if ( _part <= 0 ) then { continue };

    private _damage = _part * (_values get (["damagevehicle", "damage"] select _isUnit));
    [QGVAR(damage), [_x, _damage], _x] call CBA_fnc_targetEvent;
} forEach _objects;
