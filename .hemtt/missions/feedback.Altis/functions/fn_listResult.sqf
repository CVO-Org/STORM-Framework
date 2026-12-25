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
* ["play"] call feedback_fnc_listResult;
*
* Public: No
*/

params ["_action"];

// there is nothing to change yet
if ( _action isEqualTo "edit" && { count ([feedback_presets select feedback_listIndex select 0] call feedback_fnc_getRating) isEqualTo 0 } ) exitWith {
    systemChat localize "STR_feedback_list_noRating";
};

feedback_listResult = _action;
(findDisplay 77101) closeDisplay 1;
