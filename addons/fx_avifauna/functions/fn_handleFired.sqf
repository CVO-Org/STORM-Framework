#include "..\script_component.hpp"

/*
* Author: Zorn
* Any machine: a man has fired, on foot or from a vehicle ("FiredMan" and "Fired" of every man). Reports the shot of a unit of this
* machine as a noise for the birds, and the explosion of what it fired when that happens.
*
* Notes:
* - Every machine reports only its own units: the players on their machines, the AI where it is local. So no shot counts twice.
* - A shooter is reported once in SHOT_GAP seconds, so a burst is one noise. Both handlers run for a shot on foot, which the same
*   gap takes care of.
* - A throw and a placed charge make no noise, their explosion does.
* - With a muzzle attachment on the weapon the cause is "suppressed".
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Weapon <STRING>
* 2: Muzzle <STRING>
* 3: Mode <STRING>
* 4: Ammunition <STRING>
* 5: Magazine <STRING>
* 6: Projectile <OBJECT>
*
* Return Value:
* None
*
* Example:
* _this call storm_fx_avifauna_fnc_handleFired
*
* Public: No
*/

params ["_unit", "_weapon", "_muzzle", "", "_ammo", "", "_projectile"];

if ( !local _unit || { isNull GETMGVAR(flocks,objNull) } ) exitWith {};

// the second handler for the same shot
private _isRepeat = !isNull _projectile && { _projectile isEqualTo GETMGVAR(lastProjectile,objNull) };
GVAR(lastProjectile) = _projectile;
if ( _isRepeat ) exitWith {};

private _isExplosive = GVAR(ammo) get _ammo;
if ( isNil "_isExplosive" ) then {
    private _config = configFile >> "CfgAmmo" >> _ammo;
    _isExplosive = getNumber (_config >> "explosive") > 0 && { getNumber (_config >> "indirectHit") > 0 };
    GVAR(ammo) set [_ammo, _isExplosive];
};
if ( _isExplosive && { !isNull _projectile } ) then {
    _projectile addEventHandler ["Explode", {
        params ["", "_position"];
        [_position, "explosion"] call FUNC(report);
    }];
};

// a grenade in the hand makes no noise, and a horn has no ammunition
if ( _weapon in ["Throw", "Put"] || { _ammo isEqualTo "" } ) exitWith {};

private _time = CBA_missionTime;
if ( _time - (_unit getVariable [QGVAR(timeShot), -SHOT_GAP]) < SHOT_GAP ) exitWith {};
_unit setVariable [QGVAR(timeShot), _time];

private _isSuppressed = _muzzle isEqualTo _weapon
    && { _weapon in [primaryWeapon _unit, handgunWeapon _unit] }
    && { ((_unit weaponAccessories _weapon) param [0, ""]) isNotEqualTo "" };

private _source = eyePos _unit;
private _direction = _unit weaponDirection _weapon;
if ( !isNull _projectile ) then {
    _source = getPosASL _projectile;
    if ( vectorMagnitude velocity _projectile > 1 ) then { _direction = vectorNormalized velocity _projectile };
};

[_source, ["shot", "suppressed"] select _isSuppressed, _direction] call FUNC(report);
