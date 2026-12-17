#include "..\script_component.hpp"

/*
* Author: Zorn
* Reads an attribute of a module, in the editor and in the mission.
*
* Arguments:
* 0: Module <OBJECT>
* 1: Class name of the attribute <STRING>
* 2: Value if it isn't set <ANY>
*
* Return Value:
* Value <ANY>
*
* Example:
* [_logic, "Preset", ""] call storm_modules_fnc_readAttribute
*
* Public: No
*/

params ["_logic", "_attribute", "_default"];

if ( !is3DEN ) exitWith { _logic getVariable [_attribute, _default] };

private _property = getText (configOf _logic >> "Attributes" >> _attribute >> "property");
(_logic get3DENAttribute _property) param [0, _default]
