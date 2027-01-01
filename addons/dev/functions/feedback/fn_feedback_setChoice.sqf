#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Chooses one button of a row in the rating dialog and marks it. The first button "-" is "no answer".
*
* Arguments:
* 0: The buttons of the row <ARRAY>
* 1: Index of the button, "no answer" if there is none with it <NUMBER>
*
* Return Value:
* None
*
* Example:
* [_buttons, 4] call storm_dev_fnc_feedback_setChoice;
*
* Public: No
*/

params ["_buttons", "_index"];

if ( _index < 0 || { _index >= count _buttons } ) then { _index = 0 };
(_buttons select 0) setVariable [QGVAR(feedback_choice), _index];
{
    private _chosen = _forEachIndex isEqualTo _index;
    private _text = _x getVariable QGVAR(feedback_text);
    _x ctrlSetText ([_text, "[" + _text + "]"] select _chosen);
    _x ctrlSetBackgroundColor ([[0.2, 0.2, 0.2, 1], [1, 0.7, 0, 1]] select _chosen);
    _x ctrlSetTextColor ([[1, 1, 1, 1], [0, 0, 0, 1]] select _chosen);
} forEach _buttons;
