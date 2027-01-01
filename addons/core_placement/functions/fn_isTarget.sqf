#include "..\script_component.hpp"

/*
* Author: Zorn
* Checks if a unit takes part in the game: alive, not hidden, no spectator, no headless client, and no logic without a body.
* Effects pick no places around the others, and don't harm them.
*
* Notes:
* - It says nothing about Zeus. Who places are picked around is the rule of storm_core_placement_fnc_getTargets. Damage makes no
*   difference between a Zeus and everyone else, see storm_core_fnc_addDamage for units that can't be hurt.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* Takes part <BOOL>
*
* Example:
* [player] call storm_core_placement_fnc_isTarget
*
* Public: No
*/

params ["_unit"];

alive _unit
&& { !isObjectHidden _unit }
// headless clients, and the logics of Zeus and spectator slots
&& { !(_unit isKindOf "VirtualMan_F") }
&& { getNumber (configOf _unit >> "isPlayableLogic") isNotEqualTo 1 }
&& { !(_unit getVariable ["ace_spectator_isSet", false]) }
