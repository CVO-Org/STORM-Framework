/*
* Author: Zorn
* A soldier is out of the battle: dead, or unconscious with ACE. Counts once. Someone unconscious dies here, so nobody wakes up
* later and a side is out for good.
*
* Arguments:
* 0: Soldier <OBJECT>
*
* Return Value:
* None
*
* Example:
* [_unit] call aibattle_fnc_out;
*
* Public: No
*/

params ["_unit"];

if ( _unit getVariable ["aibattle_out", false] ) exitWith {};
_unit setVariable ["aibattle_out", true];

private _battle = aibattle_battles param [_unit getVariable "aibattle_battle", createHashMap];
if ( count _battle > 0 && { !(_battle get "over") } && { !isNil "aibattle_start" } ) then {
    private _out = _battle get "out";
    private _side = _unit getVariable "aibattle_side";
    _out set [_side, (_out select _side) + 1];
};

if ( alive _unit ) then { _unit setDamage 1 };
