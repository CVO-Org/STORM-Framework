#include "..\script_component.hpp"

/*
* Author: Zorn
* Connects the list box of the modifiers with the combo box of the storm, and fills it: a click sets or removes a check mark, and
* another storm shows its own modifiers. Those with the same name stay checked.
*
* Arguments:
* 0: List box <CONTROL>
* 1: Combo box of the storm <CONTROL>
* 2: Names of the modifiers that are checked at the start <ARRAY>
*
* Return Value:
* None
*
* Example:
* [_list, _combo, ["Red"]] call storm_modules_fnc_initModifiers
*
* Public: No
*/

params ["_list", "_combo", "_checked"];

[_list, _combo lbData lbCurSel _combo, _checked, true] call FUNC(fillModifiers);

// nothing stays selected, so the next click on the same entry counts again and one on the empty space or the scrollbar does nothing
_list ctrlAddEventHandler ["MouseButtonClick", {
    params ["_list"];
    [_list, lbCurSel _list] call FUNC(checkModifier);
    _list lbSetCurSel -1;
}];

_combo setVariable [QGVAR(modifiers), _list];
_combo ctrlAddEventHandler ["LBSelChanged", {
    params ["_combo", "_index"];
    private _list = _combo getVariable [QGVAR(modifiers), controlNull];
    [_list, _combo lbData _index, [_list] call FUNC(readModifiers)] call FUNC(fillModifiers);
}];
