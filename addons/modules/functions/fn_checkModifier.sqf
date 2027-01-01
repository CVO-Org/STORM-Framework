#include "..\script_component.hpp"

/*
* Author: Zorn
* Sets the check mark of a modifier in the list box.
*
* Arguments:
* 0: List box <CONTROL>
* 1: Index of the entry <NUMBER>
* 2: Checked <BOOL> (default: the other way round than now)
*
* Return Value:
* None
*
* Example:
* [_list, 0, true] call storm_modules_fnc_checkModifier
*
* Public: No
*/

params ["_list", "_index", "_checked"];

// nothing is selected, or the text for a storm without modifiers
if ( _list lbData _index isEqualTo "" ) exitWith {};

if ( isNil "_checked" ) then { _checked = _list lbValue _index isEqualTo 0 };

_list lbSetValue [_index, parseNumber _checked];
_list lbSetPicture [_index, [CHECK_OFF, CHECK_ON] select _checked];
