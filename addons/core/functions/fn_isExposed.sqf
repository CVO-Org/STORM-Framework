#include "..\script_component.hpp"

/*
* Author: Zorn
* Checks if the weather gets into the eyes of a unit: it is outside and wears nothing that protects them.
* For effects that depend on it, like blinking.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* The eyes are exposed <BOOL>
*
* Example:
* [player] call storm_core_fnc_isExposed
*
* Public: Yes
*/

params [ ["_unit", objNull, [objNull]] ];

!([_unit] call FUNC(hasEyeProtection)) && { [_unit] call FUNC(isOutside) }
