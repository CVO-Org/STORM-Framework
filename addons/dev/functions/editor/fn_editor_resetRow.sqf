#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The "x" button of a value row: the value of the preset again.
*
* Notes:
* - Only the row changes. Building the area again here would delete this button inside its own event, which can crash the game.
*
* Arguments:
* 0: Button of the row <CONTROL>
*
* Return Value:
* None
*
* Example:
* [_button] call storm_dev_fnc_editor_resetRow
*
* Public: No
*/

params [ ["_button", controlNull, [controlNull]] ];

private _input = _button getVariable [QGVAR(editor_input), controlNull];
if ( isNull _input ) exitWith {};
[_input, nil] call FUNC(editor_setValue);
[_input, true] call FUNC(editor_showValue);
