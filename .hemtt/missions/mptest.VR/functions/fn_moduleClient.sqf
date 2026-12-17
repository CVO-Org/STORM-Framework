/*
* Author: Zorn
* A client that is a Zeus uses the dialog of the storm module (scheduled). The module is created here, like one that a Zeus places.
*
* Arguments:
* 0: Storm preset <STRING>
* 1: Duration in minutes <NUMBER>
* 2: Intensity in percent <NUMBER>
*
* Return Value:
* 0: Dialog opened <BOOL>
* 1: The storm is in the list <BOOL>
* 2: Dialog is closed again <BOOL>
* 3: The module is gone <BOOL>
* 4: The fog preset of the mission's module is in the list for fog <BOOL>
*
* Example:
* ["mptest_storm_B", 1, 50] call mptest_fnc_moduleClient;
*
* Public: No
*/

// the dialog, see addons\modules\script_component.hpp
#define IDC_OK 1
#define IDC_PRESET 58102
#define IDC_DURATION 58103
#define IDC_INTENSITY 58105
#define IDC_FOG 58108

params ["_preset", "_minutes", "_percent"];

disableSerialization;

private _fnc_waitFor = {
    params ["_condition", "_timeout"];
    private _end = diag_tickTime + _timeout;
    waitUntil { uiSleep 0.1; (call _condition) || { diag_tickTime > _end } };
    call _condition
};
private _fnc_display = { (allDisplays select { !isNull (_x displayCtrl IDC_PRESET) }) param [0, displayNull] };

// the server has made this player a Zeus a moment ago
[{ !isNull getAssignedCuratorLogic player }, 10] call _fnc_waitFor;

private _logic = (createGroup [sideLogic, true]) createUnit ["storm_modules_Storm", getPosATL player, [], 0, "NONE"];
_logic call BIS_fnc_showCuratorAttributes;
if !( [{ !isNull (call _fnc_display) }, 5] call _fnc_waitFor ) exitWith { [false, false, false, false, false] };

private _display = call _fnc_display;
private _combo = _display displayCtrl IDC_PRESET;
private _index = -1;
for "_i" from 0 to (lbSize _combo - 1) do {
    if ( (_combo lbData _i) == _preset ) then { _index = _i };
};
_combo lbSetCurSel _index;

private _fog = _display displayCtrl IDC_FOG;
private _fogListed = false;
for "_i" from 0 to (lbSize _fog - 1) do {
    if ( (_fog lbData _i) == "mptest_moduleFog" ) then { _fogListed = true };
};
(_display displayCtrl IDC_DURATION) sliderSetPosition _minutes;
(_display displayCtrl IDC_INTENSITY) sliderSetPosition _percent;
(_display displayCtrl IDC_OK) ctrlActivate true;

private _closed = [{ isNull _display }, 5] call _fnc_waitFor;
private _gone = [{ isNull _logic }, 5] call _fnc_waitFor;

[true, _index isNotEqualTo -1, _closed, _gone, _fogListed]
