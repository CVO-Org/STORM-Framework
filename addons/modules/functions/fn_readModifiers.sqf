#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns the modifiers that are checked in the list box, in the order of the list.
*
* Arguments:
* 0: List box <CONTROL>
*
* Return Value:
* Names <ARRAY>
*
* Example:
* [_list] call storm_modules_fnc_readModifiers
*
* Public: No
*/

params ["_list"];

private _names = [];
for "_i" from 0 to (lbSize _list - 1) do {
    if ( _list lbValue _i isEqualTo 1 ) then { _names pushBack (_list lbData _i) };
};

_names
