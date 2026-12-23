#include "..\script_component.hpp"

/*
* Author: Zorn
* Checks if a unit takes part in the game as far as debris is concerned. Nothing comes down near the others, and they aren't
* harmed: Zeus players, spectators, headless clients, the dead and hidden units.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* Can be a target <BOOL>
*
* Example:
* [player] call storm_sfx_debris_fnc_isTarget
*
* Public: No
*/

params ["_unit"];

alive _unit
&& { !isObjectHidden _unit }
// headless clients and the logics a Zeus or spectator can play
&& { !(_unit isKindOf "VirtualMan_F") }
&& { isNull getAssignedCuratorLogic _unit }
&& { !(_unit getVariable ["ace_spectator_isSet", false]) }
