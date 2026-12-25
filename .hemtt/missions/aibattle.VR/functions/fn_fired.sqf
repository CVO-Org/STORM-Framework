#include "..\script_macros.hpp"

/*
* Author: Zorn
* A soldier has fired: counts the shot, and the hit when the bullet reaches an enemy. A bullet counts once, whatever it hits.
* The distance is the one to the target the soldier attacks, or to the nearest enemy, at the moment of the shot. So shots and hits
* are in the same distance class. Every magazine is replaced, nobody runs out of ammunition.
*
* Arguments:
* The arguments of the event handler "Fired" <ARRAY>
*
* Return Value:
* None
*
* Example:
* _unit addEventHandler ["Fired", { call aibattle_fnc_fired }];
*
* Public: No
*/

params ["_unit", "_weapon", "_muzzle", "", "", "_magazine", "_projectile"];

if ( _weapon isNotEqualTo primaryWeapon _unit ) exitWith {};
if ( _unit ammo _muzzle isEqualTo 0 ) then { _unit addMagazine _magazine };

private _battle = aibattle_battles param [_unit getVariable "aibattle_battle", createHashMap];
if ( isNil "aibattle_start" || { count _battle isEqualTo 0 } || { _battle get "over" } ) exitWith {};

private _side = _unit getVariable "aibattle_side";
private _now = time - aibattle_start;
_battle set ["lastShot", _now];
private _firstShot = _battle get "firstShot";
if ( _firstShot select _side < 0 ) then { _firstShot set [_side, _now] };
private _shots = _battle get "shots";
_shots set [_side, (_shots select _side) + 1];

private _target = getAttackTarget _unit;
private _distance = if ( isNull _target ) then {
    private _enemies = ((_battle get "units") select (1 - _side)) select { !(_x getVariable ["aibattle_out", false]) };
    if ( _enemies isEqualTo [] ) then { 1e6 } else { selectMin (_enemies apply { _x distance _unit }) }
} else {
    _target distance _unit
};
private _class = DISTANCE_CLASSES findIf { _distance <= _x };
if ( _class < 0 ) then { _class = count DISTANCE_CLASSES };
private _counts = (_battle get "distances") select _class;
_counts set [0, (_counts select 0) + 1];

aibattle_bullets set [hashValue _projectile, [_battle, _side, _counts]];
_projectile addEventHandler ["Deleted", { aibattle_bullets deleteAt hashValue (_this select 0) }];
_projectile addEventHandler ["HitPart", {
    params ["_projectile", "_hit"];
    private _hitSide = _hit getVariable ["aibattle_side", -1];
    if ( _hitSide < 0 ) exitWith {};
    private _bullet = aibattle_bullets deleteAt hashValue _projectile;
    if ( isNil "_bullet" ) exitWith {};
    _bullet params ["_battle", "_side", "_counts"];
    // a bullet can still fly when the battle is over
    if ( _battle get "over" ) exitWith {};
    if ( _hitSide isEqualTo _side ) exitWith { _battle set ["friendlyHits", (_battle get "friendlyHits") + 1] };

    private _hits = _battle get "hits";
    _hits set [_side, (_hits select _side) + 1];
    _counts set [1, (_counts select 1) + 1];
}];
