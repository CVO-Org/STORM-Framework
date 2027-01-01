#include "..\script_component.hpp"

/*
* Author: Zorn
* Fills a combo box with the effect presets of one effect. Used in Eden and Zeus.
*
* Notes:
* - The default preset of an effect is left out: a storm only uses it to change its entries. So for the fog, only the presets of modules
*   and missions are in the list.
*
* Arguments:
* 0: Combo box <CONTROL>
* 1: Effect preset to select, not case-sensitive. "" for the first entry <STRING>
* 2: Effect <STRING>
* 3: true for what a module can start from: without the presets of other modules, because those may not exist yet.
*    false for what a storm can use instead of its own preset <BOOL> (default: false)
*
* Return Value:
* None
*
* Example:
* [_combo, "", "fog"] call storm_modules_fnc_fillEffectPresets
*
* Public: No
*/

params ["_combo", "_selected", "_effect", ["_startFrom", false]];

if ( is3DEN ) then { [] call FUNC(addPresets) };

private _added = missionNamespace getVariable [QEGVAR(core,addedPresets), createHashMap];
private _default = (["CfgStorm_Effects", _effect] call EFUNC(core,loadClass)) getOrDefault ["defaultpreset", ""];
private _own = [];
private _others = [];
{
    private _name = _x select 0;
    private _preset = ["CfgStorm_EffectPresets", _name] call EFUNC(core,loadClass);
    if ( (_preset getOrDefault ["effect", ""]) != _effect || { _name == _default } ) then { continue };

    if ( toLowerANSI _name in _added ) then { _own pushBack _x } else { _others pushBack _x };
} forEach (["CfgStorm_EffectPresets"] call EFUNC(core,listPresets));

// presets from modules are the reason to open this list, so they come before the others
private _entries = if ( _startFrom ) then {
    [["", LLSTRING(startFrom_nothing)]] + _others
} else {
    [["", LLSTRING(effect_fromStorm)]] + _own + _others
};

[_combo, _entries, _selected] call FUNC(fillList);
