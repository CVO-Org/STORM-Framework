/*
* Author: Zorn
* Button "Reset ratings" of the list: forgets all ratings in the profile, after a second click on the button.
* The RPT files keep them, but tools\feedback-report.ps1 starts again after a reset.
*
* Arguments:
* 0: Button <CONTROL>
*
* Return Value:
* None
*
* Example:
* [_button] call feedback_fnc_reset;
*
* Public: No
*/

params ["_button"];

if ( diag_tickTime > _button getVariable ["feedback_until", 0] ) exitWith {
    _button setVariable ["feedback_until", diag_tickTime + 5];
    _button ctrlSetText localize "STR_feedback_list_resetSure";
    _button ctrlSetTextColor [1, 0.4, 0.3, 1];
    _button spawn {
        uiSleep 5;
        if ( isNull _this ) exitWith {};
        _this ctrlSetText localize "STR_feedback_list_reset";
        _this ctrlSetTextColor [1, 1, 1, 1];
    };
};

feedback_ratings = createHashMap;
if ( !feedback_selftest ) then {
    profileNamespace setVariable ["storm_feedback_ratings", nil];
    saveProfileNamespace;
};
["reset", feedback_round] call feedback_fnc_log;
// the list opens again without the ratings
["reset"] call feedback_fnc_listResult;
