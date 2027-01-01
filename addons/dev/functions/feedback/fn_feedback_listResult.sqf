#include "..\..\script_component.hpp"

/*
* Author: Zorn
* A button of the storm list was pressed: closes the list with that action.
*
* Arguments:
* 0: Action, see fn_list.sqf <STRING>
*
* Return Value:
* None
*
* Example:
* ["play"] call storm_dev_fnc_feedback_listResult;
*
* Public: No
*/

params ["_action"];

// there is nothing to change yet
if ( _action isEqualTo "edit" && { count ([GVAR(feedback_presets) select GVAR(feedback_listIndex) select 0] call FUNC(feedback_getRating)) isEqualTo 0 } ) exitWith {
    systemChat LLSTRING(feedback_list_noRating);
};

GVAR(feedback_listResult) = _action;
(findDisplay 77101) closeDisplay 1;
