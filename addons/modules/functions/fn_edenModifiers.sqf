#include "..\script_component.hpp"

/*
* Author: Zorn
* Editor: connects the attribute of the modifiers with the attribute of the storm. The game loads them one by one, so both call this
* and the second one finds the other.
*
* Arguments:
* 0: Which control is ready: "storm" or "modifiers" <STRING>
* 1: Combo box of the storm or list box of the modifiers <CONTROL>
* 2: Saved modifiers, separated by commas. Only for "modifiers" <STRING> (default: "")
*
* Return Value:
* None
*
* Example:
* ["modifiers", _list, "Red,Thunder"] call storm_modules_fnc_edenModifiers
*
* Public: No
*/

params ["_type", "_control", ["_saved", ""]];

private _display = ctrlParent _control;
_display setVariable [QGVAR(edenControl_) + _type, _control];
if ( _type isEqualTo "modifiers" ) then { _display setVariable [QGVAR(edenSaved), _saved] };

private _combo = _display getVariable [QGVAR(edenControl_storm), controlNull];
private _list = _display getVariable [QGVAR(edenControl_modifiers), controlNull];
if ( isNull _combo || { isNull _list } ) exitWith {};

// both are loaded twice: when they are created and when they get their value
private _checked = (_display getVariable [QGVAR(edenSaved), ""]) splitString ", ";
if ( (_list getVariable [QGVAR(storm), controlNull]) isEqualTo _combo ) exitWith {
    [_list, _combo lbData lbCurSel _combo, _checked, true] call FUNC(fillModifiers);
};
_list setVariable [QGVAR(storm), _combo];
[_list, _combo, _checked] call FUNC(initModifiers);
