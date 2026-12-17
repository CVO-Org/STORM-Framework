#include "..\script_component.hpp"

/*
* Author: Zorn
* Function of the modules for effect presets. Called by the module framework of the game.
*
* Arguments:
* 0: Mode, "init" in the mission, others in the editor <STRING>
* 1: Arguments of the mode, the first one is the module <ARRAY>
*
* Return Value:
* None
*
* Example:
* ["init", [_logic, true, false]] call storm_modules_fnc_modulePreset
*
* Public: No
*/

params [ ["_mode", "", [""]], ["_input", [], [[]]] ];
_input params [ ["_logic", objNull, [objNull]] ];

if ( _mode == "attributesChanged3DEN" ) exitWith { [_logic] call FUNC(edenCheckPreset) };
if ( _mode != "init" || { is3DEN } || { !isServer } ) exitWith {};

// also without a storm module: a Zeus or a script may use the presets
[{ CBA_missionTime > 0 }, { [] call FUNC(addPresets) }] call CBA_fnc_waitUntilAndExecute;
