#include "..\script_component.hpp"

/*
* Author: Zorn
* Fills a list box with the modifiers of a storm, each with a check mark. Used in Eden and Zeus.
*
* Notes:
* - The data of an entry is the class name, the value is 1 if it is checked.
*
* Arguments:
* 0: List box <CONTROL>
* 1: Storm, not case-sensitive <STRING>
* 2: Names of the modifiers that are checked, not case-sensitive <ARRAY>
* 3: Keep names that the storm doesn't have, marked as not found. For saved ones, for example without the mod of the storm: otherwise
*    saving the attributes would remove them silently <BOOL> (default: false)
*
* Return Value:
* None
*
* Example:
* [_list, "Sandstorm", ["Red"]] call storm_modules_fnc_fillModifiers
*
* Public: No
*/

params ["_list", "_storm", "_checked", ["_keepMissing", false]];

_checked = _checked apply { toLowerANSI _x };
private _entries = [_storm] call EFUNC(core,listModifiers);

if ( _keepMissing ) then {
    private _names = _entries apply { toLowerANSI (_x select 0) };
    _entries append (_checked select { !(_x in _names) } apply { [_x, format [LLSTRING(preset_missing), _x]] });
};

lbClear _list;
{
    _x params ["_name", "_displayName", ["_description", ""]];
    private _index = _list lbAdd _displayName;
    _list lbSetData [_index, _name];
    _list lbSetTooltip [_index, ([_description, _name] - [""]) joinString toString [10]];
    [_list, _index, toLowerANSI _name in _checked] call FUNC(checkModifier);
} forEach _entries;

if ( _entries isEqualTo [] ) then { _list lbAdd LLSTRING(modifiers_none) };
_list lbSetCurSel -1;
