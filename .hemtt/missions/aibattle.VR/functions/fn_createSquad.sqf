#include "..\script_macros.hpp"

/*
* Author: Zorn
* Creates a squad in a line, facing the enemy. It stands still and ignores enemies until fn_pass.sqf starts the battle.
*
* Arguments:
* 0: Battle <HASHMAP>
* 1: Index of the side, 0 west and 1 east <NUMBER>
* 2: Middle of the line <ARRAY>
* 3: Direction to the enemy <NUMBER>
*
* Return Value:
* Group <GROUP>
*
* Example:
* [_battle, 0, [1096, 896, 0], 0] call aibattle_fnc_createSquad;
*
* Public: No
*/

params ["_battle", "_sideIndex", "_position", "_dir"];

private _side = SIDES select _sideIndex;
private _group = createGroup [_side, true];
private _classes = SQUAD;

{
    private _offset = (_forEachIndex - (count _classes - 1) / 2) * UNIT_SPACING;
    private _place = _position getPos [_offset, _dir + 90];
    // the same classes on both sides: the side comes from the group
    private _unit = _group createUnit [_x, _place, [], 0, "CAN_COLLIDE"];
    [_unit] joinSilent _group;
    _unit setPosATL [_place select 0, _place select 1, 0];
    _unit setDir _dir;
    _unit setSkill SKILL;

    // only bullets, and nobody treats wounds
    removeAllItems _unit;
    { if ( _x isKindOf ["HandGrenade", configFile >> "CfgMagazines"] ) then { _unit removeMagazine _x } } forEach magazines _unit;
    if ( secondaryWeapon _unit isNotEqualTo "" ) then { _unit removeWeapon secondaryWeapon _unit };

    { _unit disableAI _x } forEach ["TARGET", "AUTOTARGET", "PATH"];
    _unit setVariable ["aibattle_battle", _battle get "index"];
    _unit setVariable ["aibattle_side", _sideIndex];
    _unit addEventHandler ["Fired", { call aibattle_fnc_fired }];
    _unit addEventHandler ["Killed", { [_this select 0] call aibattle_fnc_out }];
} forEach _classes;

_group setFormation "LINE";
_group setFormDir _dir;
_group setBehaviour "AWARE";
_group setCombatMode "RED";
_group setSpeedMode "NORMAL";

((_battle get "units") select _sideIndex) append units _group;
((_battle get "groups") select _sideIndex) pushBack _group;
_group
