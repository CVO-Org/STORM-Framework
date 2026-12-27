#include "..\script_component.hpp"

/*
* Author: Zorn
* Checks if an object is a building that an impact can destroy. Not one that is invulnerable or hidden, and not one that the game
* has no ruin for.
*
* Arguments:
* 0: Object <OBJECT>
*
* Return Value:
* Can collapse <BOOL>
*
* Example:
* [nearestBuilding player] call storm_sfx_debris_fnc_canCollapse
*
* Public: No
*/

params ["_object"];

_object isKindOf "House"
&& { damage _object < 1 }
&& { isDamageAllowed _object }
&& { !isObjectHidden _object }
&& { !((toLowerANSI getText (configOf _object >> "destrType")) in ["", "destructno"]) }
