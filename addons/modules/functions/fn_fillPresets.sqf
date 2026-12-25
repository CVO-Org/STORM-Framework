#include "..\script_component.hpp"

/*
* Author: Zorn
* Fills a combo box with all storms and selects one. The class name is the data of an entry, the tooltip describes the storm. Used in
* Eden and Zeus.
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

private _presets = ["CfgStorm_Presets"] call EFUNC(core,listPresets);
if ( _presets isEqualTo [] && { _selected isEqualTo "" } ) then { _presets = [["", LLSTRING(preset_none)]] };

// what the storm is like, in the tooltip
_presets = _presets apply { [_x select 0, _x select 1, (["CfgStorm_Presets", _x select 0] call EFUNC(core,loadClass)) getOrDefault ["description", ""]] };

[_combo, _presets, _selected] call FUNC(fillList);
