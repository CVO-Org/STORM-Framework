#include "..\script_component.hpp"

/*
* Author: Zorn
* Connects a slider with the edit box next to it. The slider always holds the value, also while somebody is typing.
*
* Arguments:
* 0: Slider <CONTROL>
* 1: Edit box <CONTROL>
* 2: Start value <NUMBER>
*
* Return Value:
* None
*
* Example:
* [_slider, _edit, 10] call storm_modules_fnc_initSlider
*
* Public: No
*/

params ["_slider", "_edit", "_value"];

_slider setVariable [QGVAR(edit), _edit];
_edit setVariable [QGVAR(slider), _slider];

_slider sliderSetSpeed [1, 5];
_slider sliderSetPosition _value;
_edit ctrlSetText str _value;

// whole numbers with the slider
_slider ctrlAddEventHandler ["SliderPosChanged", {
    params ["_slider", "_value"];
    _slider sliderSetPosition round _value;
    (_slider getVariable QGVAR(edit)) ctrlSetText str round _value;
}];

// the edit box also takes 0.5 and 0,5. Not only when it loses the focus: Enter confirms the dialog directly
_edit ctrlAddEventHandler ["KeyUp", {
    params ["_edit"];
    (_edit getVariable QGVAR(slider)) sliderSetPosition parseNumber (ctrlText _edit regexReplace [",", "."]);
}];

// show the value that is really used, for example after a number that is too high
_edit ctrlAddEventHandler ["KillFocus", {
    params ["_edit"];
    _edit ctrlSetText str sliderPosition (_edit getVariable QGVAR(slider));
}];
