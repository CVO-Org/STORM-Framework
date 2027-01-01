#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns the key of a place for a HashMap. The position as text, because a reference to an object of the terrain can become null.
*
* Arguments:
* 0: Place, an object or a position ASL <OBJECT or ARRAY>
*
* Return Value:
* Key <STRING>
*
* Example:
* [cursorObject] call storm_core_placement_fnc_getKey
*
* Public: No
*/

params ["_place"];

if ( _place isEqualType objNull ) exitWith { str getPosWorld _place };

str _place
