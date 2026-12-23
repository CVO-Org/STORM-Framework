#include "..\script_component.hpp"

// 0 is outside, 1 is inside a building
#define SHELTER 0.5

// metres above the head or a vehicle in which a roof protects, enough for a hangar
#define ROOF_HEIGHT 20

// A wound in ACE gets 10 % more or less by chance. With this, damage 1 is always enough for a fatal one
#define ACE_FACTOR 1.2

// parts of an object that isn't destroyed stay below the damage at which a hull or a fuel tank explodes
#define PART_MAX 0.85

/*
* Author: Zorn
* Harms a local unit or vehicle that was close to an impact. Nothing happens to invulnerable ones, and under a roof.
*
* Notes:
* - Not storm_core_fnc_isOutside: for it, an object of this effect above the unit would be a roof, and so would a tree.
*   What stops an object protects from it, so both use storm_sfx_debris_fnc_traceLine.
* - With ACE medical a unit gets a wound like from a blow ("punch"), always exactly one. "collision" splits the damage into two wounds
*   by chance, and two small ones aren't fatal. From damage 1 on it is at the head, which is fatal as far as the settings of ACE
*   allow it.
*
* Arguments:
* 0: Unit or vehicle <OBJECT>
* 1: Damage to add, 1 or more kills or destroys it <NUMBER>
*
* Return Value:
* None
*
* Example:
* [player, 0.5] call storm_sfx_debris_fnc_damageObject
*
* Public: No
*/

params ["_object", "_damage"];

if ( !alive _object || { !isDamageAllowed _object } ) exitWith {};

private _isUnit = _object isKindOf "CAManBase";
if ( _isUnit && { insideBuilding _object > SHELTER } ) exitWith {};

private _head = if ( _isUnit ) then { eyePos _object } else { getPosWorld _object };
if ( [_head, _head vectorAdd [0, 0, ROOF_HEIGHT]] call FUNC(traceLine) isNotEqualTo [] ) exitWith {};

if ( _isUnit ) exitWith {
    if ( isNil "ace_medical_fnc_addDamageToUnit" ) exitWith {
        _object setDamage (((damage _object) + _damage) min 1);
    };

    if !( _object getVariable ["ace_medical_allowDamage", true] ) exitWith {};
    private _bodyPart = if ( _damage >= 1 ) then { "Head" } else { selectRandom ["Body", "LeftArm", "RightArm", "LeftLeg", "RightLeg"] };
    [_object, _damage * ACE_FACTOR, _bodyPart, "punch", objNull, [], false] call ace_medical_fnc_addDamageToUnit;
};

if ( _damage >= 1 ) exitWith { _object setDamage 1 };

private _parts = (getAllHitPointsDamage _object) param [2, []];
if ( _parts isEqualTo [] ) exitWith { _object setDamage ((damage _object) max (((damage _object) + _damage) min PART_MAX)) };
{
    private _new = (_x + _damage) min PART_MAX;
    if ( _new > _x ) then { _object setHitIndex [_forEachIndex, _new] };
} forEach _parts;
