#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Opens the dialog of the editor. Esc closes it, a storm keeps running.
*
* Arguments:
* None
*
* Return Value:
* Dialog was opened <BOOL>
*
* Example:
* [] call storm_dev_fnc_editor_open
*
* Public: No
*/

if ( !isNull findDisplay IDD_EDITOR ) exitWith { false };

createDialog QGVAR(editor_Dialog)
