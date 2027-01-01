#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Fills the list of the library: name, base storm and when it was saved.
*
* Arguments:
* 0: Dialog <DISPLAY>
* 1: Entry to select, by index <NUMBER> (default: the selected one)
*
* Return Value:
* None
*
* Example:
* [_display] call storm_dev_fnc_editor_fillLibrary
*
* Public: No
*/

params [ ["_display", displayNull, [displayNull]], ["_select", -2, [0]] ];

if ( isNull _display ) exitWith {};

private _list = _display displayCtrl IDC_EDITOR_LIB_LIST;
if ( _select isEqualTo -2 ) then { _select = lbCurSel _list };
lbClear _list;

{
    _x params ["", "_name", "_base", "", "", "_saved"];
    private _index = _list lbAdd _name;
    _list lbSetTextRight [_index, _saved];
    _list lbSetTooltip [_index, format ["%1%2%3", _base, toString [10], _saved]];
} forEach (profileNamespace getVariable [LIBRARY_VARIABLE, []]);

if ( lbSize _list > 0 ) then { _list lbSetCurSel ((_select max 0) min (lbSize _list - 1)) };

(_display displayCtrl IDC_EDITOR_LIB_PREFIX) ctrlSetText ((uiNamespace getVariable [EDITOR_SETTINGS, createHashMap]) getOrDefault ["prefix", "custom_"]);
