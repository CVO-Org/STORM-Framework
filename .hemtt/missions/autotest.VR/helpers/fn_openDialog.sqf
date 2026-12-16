/*
* Author: Zorn
* Opens the Zeus dialog of a storm module through the same function as the game does when a Zeus has placed it.
* The player has to be a Zeus.
*
* Arguments:
* 0: Module <OBJECT>
*
* Return Value:
* Display, displayNull if it didn't open <DISPLAY>
*
* Example:
* [_logic] call autotest_helper_fnc_openDialog;
*
* Public: No
*/

#define IDC_STORM_GROUP 58100

params ["_logic"];

disableSerialization;

private _fnc_find = {
    private _all = allDisplays select { !isNull (_x displayCtrl IDC_STORM_GROUP) };
    _all param [0, displayNull]
};

_logic call BIS_fnc_showCuratorAttributes;
[{ !isNull (call _fnc_find) }, 5] call autotest_fnc_waitFor;

call _fnc_find
