#include "..\script_component.hpp"

// metres above a vehicle in which a roof protects it, enough for a hangar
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
* - With ACE medical a unit gets a wound like from a collision. From damage 1 on it is at the head, which is fatal as far as the
*   settings of ACE allow it.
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

if ( _object isKindOf "CAManBase" ) exitWith {
    if !( [_object] call EFUNC(core,isOutside) ) exitWith {};

    if ( isNil "ace_medical_fnc_addDamageToUnit" ) exitWith {
        _object setDamage (((damage _object) + _damage) min 1);
    };

    if !( _object getVariable ["ace_medical_allowDamage", true] ) exitWith {};
    private _bodyPart = if ( _damage >= 1 ) then { "Head" } else { selectRandom ["Body", "LeftArm", "RightArm", "LeftLeg", "RightLeg"] };
    [_object, _damage * ACE_FACTOR, _bodyPart, "collision", objNull, [], false] call ace_medical_fnc_addDamageToUnit;
};

private _center = getPosWorld _object;
private _above = lineIntersectsSurfaces [_center, _center vectorAdd [0, 0, ROOF_HEIGHT], _object, objNull, true, -1, "GEOM", "FIRE"];
if ( _above findIf { (_x select 2) isKindOf "House" || { (_x select 3) isKindOf "House" } } > -1 ) exitWith {};

if ( _damage >= 1 ) exitWith { _object setDamage 1 };

private _parts = (getAllHitPointsDamage _object) param [2, []];
if ( _parts isEqualTo [] ) exitWith { _object setDamage ((damage _object) max (((damage _object) + _damage) min PART_MAX)) };
{
    private _new = (_x + _damage) min PART_MAX;
    if ( _new > _x ) then { _object setHitIndex [_forEachIndex, _new] };
} forEach _parts;
