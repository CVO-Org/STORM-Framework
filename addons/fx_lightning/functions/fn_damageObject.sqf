#include "..\script_component.hpp"

// 0 is outside, 1 is inside a building
#define SHELTER 0.5

/*
* Author: Zorn
* Harms a local unit or vehicle that was close to a strike: a burn with ACE medical. Nothing happens to invulnerable ones, and to
* units inside a building.
*
* Arguments:
* 0: Unit or vehicle <OBJECT>
* 1: Damage to add, 1 or more kills or destroys it <NUMBER>
*
* Return Value:
* None
*
* Example:
* [player, 0.5] call storm_sfx_lightning_fnc_damageObject
*
* Public: No
*/

params ["_object", "_damage"];

if ( _object isKindOf "CAManBase" && { insideBuilding _object > SHELTER } ) exitWith {};

[_object, _damage, "burn"] call EFUNC(core,addDamage);
