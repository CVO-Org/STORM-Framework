#include "..\script_component.hpp"

// 0 is outside, 1 is inside a building
#define SHELTER 0.5

// metres above the head or a vehicle in which a roof protects, enough for a hangar
#define ROOF_HEIGHT 20

/*
* Author: Zorn
* Harms a local unit or vehicle that was close to an impact. Nothing happens to invulnerable ones, and under a roof.
*
* Notes:
* - Not storm_core_fnc_isOutside: for it, an object of this effect above the unit would be a roof, and so would a tree.
*   What stops an object protects from it, so both use storm_sfx_debris_fnc_traceLine.
* - With ACE medical a unit gets a wound like from a blow ("punch"), always exactly one. "collision" splits the damage into two wounds
*   by chance, and two small ones aren't fatal.
*
* Arguments:
* 0: Unit or vehicle <OBJECT>
* 1: Damage to add, 1 or more kills or destroys it <NUMBER>
* 2: A roof doesn't protect it, because the building collapses <BOOL> (default: false)
*
* Return Value:
* None
*
* Example:
* [player, 0.5] call storm_sfx_debris_fnc_damageObject
*
* Public: No
*/

params ["_object", "_damage", ["_ignoreRoof", false]];

private _isUnit = _object isKindOf "CAManBase";
if ( !_ignoreRoof && { _isUnit } && { insideBuilding _object > SHELTER } ) exitWith {};

private _head = if ( _isUnit ) then { eyePos _object } else { getPosWorld _object };
if ( !_ignoreRoof && { [_head, _head vectorAdd [0, 0, ROOF_HEIGHT]] call FUNC(traceLine) isNotEqualTo [] } ) exitWith {};

[_object, _damage, "punch"] call EFUNC(core,addDamage);
