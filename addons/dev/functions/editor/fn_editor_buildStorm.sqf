#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Turns the storm of the dialog into a storm that can be requested. Effect presets in the running storm can't change, so every call
* adds new ones (see "Changed values in the running storm" in docs\DESIGN.md):
* - a storm if anything differs from the base storm: storm_dev_editor_<n>, from storm_core_fnc_addStorm
* - an effect preset per changed one in a list: storm_dev_editor_<n>_<effect>_<i>, from storm_core_fnc_addEffectPreset
*
* Arguments:
* None
*
* Return Value:
* Storm to request: the base storm if nothing differs. Empty if it couldn't be added <STRING>
*
* Example:
* [] call storm_dev_fnc_editor_buildStorm
*
* Public: No
*/

private _settings = uiNamespace getVariable [EDITOR_SETTINGS, createHashMap];
private _base = _settings getOrDefault ["base", ""];
private _values = _settings getOrDefault ["values", createHashMap];
private _effects = _settings getOrDefault ["effects", createHashMap];

GVAR(editor_counter) = (missionNamespace getVariable [QGVAR(editor_counter), 0]) + 1;

private _names = createHashMap;
{
    private _effect = _x;
    if ( ((["CfgStorm_Effects", _effect] call EFUNC(core,loadClass)) getOrDefault ["stackable", 0]) isNotEqualTo 1 ) then { continue };
    {
        private _changed = _values getOrDefault [toLowerANSI _x, createHashMap];
        private _name = format ["storm_dev_editor_%1_%2_%3", GVAR(editor_counter), _effect, _forEachIndex];
        // addEffectPreset logs why it fails. Then the effect preset of the mod is used
        if ( count _changed > 0 && { [_name, _x, _changed] call EFUNC(core,addEffectPreset) } ) then { _names set [toLowerANSI _x, _name] };
    } forEach (_y get "presets");
} forEach _effects;

private _changes = [_base, _effects, _values, _names] call FUNC(editor_toStorm);
if ( count _changes isEqualTo 0 ) exitWith { _base };

private _name = format ["storm_dev_editor_%1", GVAR(editor_counter)];
if !( [_name, _base, _changes, _settings getOrDefault ["name", ""]] call EFUNC(core,addStorm) ) exitWith { "" };
_name
