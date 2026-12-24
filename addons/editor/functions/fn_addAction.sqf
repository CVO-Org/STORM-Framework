#include "..\script_component.hpp"

/*
* Author: Zorn
* Adds the action that opens the editor to a unit.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* None
*
* Example:
* [player] call storm_editor_fnc_addAction
*
* Public: No
*/

params [ ["_unit", objNull, [objNull]] ];

if ( isNull _unit ) exitWith {};

_unit addAction [
    format ["<t color='#E0A84A'>%1</t>", LLSTRING(action)],
    { [] call FUNC(open) },
    nil,
    1.5,        // high in the list
    false,      // not in the middle of the screen
    true,
    "",
    "_target isEqualTo _this"
];
