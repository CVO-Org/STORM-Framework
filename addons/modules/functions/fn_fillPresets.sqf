#include "..\script_component.hpp"

/*
* Author: Zorn
* Fills a combo box with all storms and selects one. The class name is the data of an entry. Used in Eden and Zeus.
*
* Arguments:
* 0: Combo box <CONTROL>
* 1: Storm preset to select, not case-sensitive. "" for the first one <STRING> (default: "")
*
* Return Value:
* None
*
* Example:
* [_combo, "storm_presets_SnowStorm"] call storm_modules_fnc_fillPresets
*
* Public: No
*/

params [ ["_combo", controlNull, [controlNull]], ["_selected", "", [""]] ];

lbClear _combo;

private _presets = ["CfgStorm_Presets"] call EFUNC(core,listPresets);
private _index = _presets findIf { (_x select 0) == _selected };

if ( _selected isEqualTo "" ) then {
    _index = 0;
} else {
    // keep the name of a storm that isn't there, for example without its mod. Otherwise saving would replace it silently
    if ( _index isEqualTo -1 ) then { _index = _presets pushBack [_selected, format [LLSTRING(preset_missing), _selected]] };
};

if ( _presets isEqualTo [] ) then { _presets = [["", LLSTRING(preset_none)]] };

{
    _x params ["_name", "_displayName"];
    private _entry = _combo lbAdd _displayName;
    _combo lbSetData [_entry, _name];
    _combo lbSetTooltip [_entry, _name];
} forEach _presets;

_combo lbSetCurSel _index;
