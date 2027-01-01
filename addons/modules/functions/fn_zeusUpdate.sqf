#include "..\script_component.hpp"

// OK button of the game's dialogs
#define IDC_OK 1

/*
* Author: Zorn
* Zeus dialog: turns off what isn't needed to end the storm, and the OK button if there is no storm to start.
*
* Arguments:
* 0: Display <DISPLAY>
*
* Return Value:
* None
*
* Example:
* [_display] call storm_modules_fnc_zeusUpdate
*
* Public: No
*/

params ["_display"];

private _start = lbCurSel (_display displayCtrl IDC_STORM_ACTION) isEqualTo 0;
private _preset = _display displayCtrl IDC_STORM_PRESET;

// the lists of the effects too, all of STORM_EFFECTS
{ (_display displayCtrl _x) ctrlEnable _start } forEach (
    [IDC_STORM_PRESET, IDC_STORM_MODIFIERS, IDC_STORM_VIEW_DISTANCE, IDC_STORM_INTENSITY, IDC_STORM_INTENSITY_EDIT] + (STORM_EFFECTS apply { _x select 2 })
);
(_display displayCtrl IDC_OK) ctrlEnable (!_start || { _preset lbData lbCurSel _preset isNotEqualTo "" });
