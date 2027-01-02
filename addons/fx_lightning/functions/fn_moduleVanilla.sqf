#include "..\script_component.hpp"

/*
* Author: Zorn
* Function of the lightning module of the game (ModuleLightning_F). The server setting storm_sfx_lightning_set_vanilla
* decides: the original, or one of our strikes. Scripts that call BIS_fnc_moduleLightning always get the original.
*
* Arguments:
* 0: Module <OBJECT>
* 1: Synchronised units <ARRAY>
* 2: Activated <BOOL>
*
* Return Value:
* None
*
* Example:
* [_logic, [], true] call storm_sfx_lightning_fnc_moduleVanilla
*
* Public: No
*/

params ["_logic", ["_units", []], ["_activated", true]];

private _preset = GETMGVAR(set_vanilla,"");

// the original sleeps
if ( _preset isEqualTo "" ) exitWith { _this spawn BIS_fnc_moduleLightning };

[_logic, _units, _activated, _preset] call FUNC(moduleStrike);
