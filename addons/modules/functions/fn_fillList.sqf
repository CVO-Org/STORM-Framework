#include "..\script_component.hpp"

/*
* Author: Zorn
* Fills a combo box and selects an entry. A selected name that isn't in the list is added and marked, for example without its mod.
* Otherwise saving the attributes would replace it silently.
*
* Arguments:
* 0: Combo box <CONTROL>
* 1: Entries: [class name, text, description for the tooltip (default: none)] <ARRAY>
* 2: Class name to select, not case-sensitive. "" for the first entry <STRING>
*
* Return Value:
* None
*
* Example:
* [_combo, [["storm_presets_SnowStorm", "Snowstorm"]], ""] call storm_modules_fnc_fillList
*
* Public: No
*/

params ["_combo", "_entries", "_selected"];

_entries = +_entries;
private _index = 0;
if ( _selected isNotEqualTo "" ) then {
    _index = _entries findIf { (_x select 0) == _selected };
    if ( _index isEqualTo -1 ) then { _index = _entries pushBack [_selected, format [LLSTRING(preset_missing), _selected]] };
};

lbClear _combo;
{
    _x params ["_name", "_displayName", ["_description", ""]];
    private _entry = _combo lbAdd _displayName;
    _combo lbSetData [_entry, _name];
    _combo lbSetTooltip [_entry, ([_description, _name] - [""]) joinString toString [10]];
} forEach _entries;

_combo lbSetCurSel _index;
