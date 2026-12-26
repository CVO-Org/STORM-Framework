#include "..\script_component.hpp"

// A wound in ACE gets 10 % more or less by chance. With this, damage 1 is always enough for a fatal one
#define ACE_FACTOR 1.2

// parts of a vehicle that isn't destroyed stay below the damage at which a hull or a fuel tank explodes
#define PART_MAX 0.85

/*
* Author: Zorn
* Adds damage to a local unit or vehicle. Nothing happens to invulnerable ones.
*
* Notes:
* - With ACE medical a unit gets a wound. From damage 1 on it is at the head, which is fatal as far as the settings of ACE allow it.
* - Less than 1 never destroys a vehicle.
*
* Arguments:
* 0: Unit or vehicle <OBJECT>
* 1: Damage to add, 1 or more kills or destroys it <NUMBER>
* 2: Damage type of ACE medical <STRING> (default: "punch")
*
* Return Value:
* None
*
* Example:
* [player, 0.5, "burn"] call storm_core_fnc_addDamage
*
* Public: No
*/

params ["_object", "_damage", ["_type", "punch"]];

if ( !alive _object || { !isDamageAllowed _object } ) exitWith {};

private _isUnit = _object isKindOf "CAManBase";

if ( _isUnit && { !isNil "ace_medical_fnc_addDamageToUnit" } ) exitWith {
    if !( _object getVariable ["ace_medical_allowDamage", true] ) exitWith {};
    private _bodyPart = if ( _damage >= 1 ) then { "Head" } else { selectRandom ["Body", "LeftArm", "RightArm", "LeftLeg", "RightLeg"] };
    [_object, _damage * ACE_FACTOR, _bodyPart, _type, objNull, [], false] call ace_medical_fnc_addDamageToUnit;
};

private _total = (damage _object) + _damage;
if ( _damage >= 1 || { _isUnit && { _total >= 1 } } ) exitWith { _object setDamage 1 };

private _parts = (getAllHitPointsDamage _object) param [2, []];

if ( _isUnit ) exitWith {
    // it sets every part to the same damage, so a leg that was worse off would heal
    _object setDamage _total;
    { if ( _x > _total ) then { _object setHitIndex [_forEachIndex, _x] } } forEach _parts;
};

if ( _parts isEqualTo [] ) exitWith { _object setDamage ((damage _object) max (_total min PART_MAX)) };
{
    private _new = (_x + _damage) min PART_MAX;
    if ( _new > _x ) then { _object setHitIndex [_forEachIndex, _new] };
} forEach _parts;
