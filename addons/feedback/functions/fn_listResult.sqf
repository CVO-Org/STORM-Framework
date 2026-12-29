#include "..\script_component.hpp"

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
* ["play"] call storm_feedback_fnc_listResult;
*
* Public: No
*/

params ["_action"];

// there is nothing to change yet
if ( _action isEqualTo "edit" && { count ([GVAR(presets) select GVAR(listIndex) select 0] call FUNC(getRating)) isEqualTo 0 } ) exitWith {
    systemChat LLSTRING(list_noRating);
};

GVAR(listResult) = _action;
(findDisplay 77101) closeDisplay 1;
