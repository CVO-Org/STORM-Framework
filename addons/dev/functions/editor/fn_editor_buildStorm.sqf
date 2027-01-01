#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Turns the storm of the dialog into a storm preset that can be requested. Presets in the running storm can't change, so every call
* adds new ones (see "Changed values in the running storm" in extras\design\DESIGN.md):
* - an effect preset per preset with changed values: storm_dev_editor_<n>_<effect>_<i>, from storm_core_fnc_addEffectPreset
* - a storm preset if anything differs from the base storm: storm_dev_editor_<n>, from storm_core_fnc_addStormPreset
*
* Arguments:
* None
*
* Return Value:
* Storm preset to request: the base storm if nothing differs. Empty if it couldn't be added <STRING>
*
* Example:
* [] call storm_dev_fnc_editor_buildStorm
*
* Public: No
*/

private _settings = uiNamespace getVariable [EDITOR_SETTINGS, createHashMap];
private _base = _settings getOrDefault ["base", ""];
private _values = _settings getOrDefault ["values", createHashMap];
private _baseEffects = [_base] call FUNC(editor_baseEffects);

GVAR(editor_counter) = (missionNamespace getVariable [QGVAR(editor_counter), 0]) + 1;

private _changes = createHashMap;
{
    private _effect = _x;
    private _group = _y;
    private _presets = [];
    {
        private _changed = _values getOrDefault [toLowerANSI _x, createHashMap];
        private _name = format ["storm_dev_editor_%1_%2_%3", GVAR(editor_counter), _effect, _forEachIndex];
        // addEffectPreset logs why it fails. Then the preset of the mod is used
        if ( count _changed > 0 && { [_name, _x, _changed] call EFUNC(core,addEffectPreset) } ) then {
            _presets pushBack _name;
        } else {
            _presets pushBack _x;
        };
    } forEach (_group get "presets");
    private _baseGroup = _baseEffects getOrDefault [_effect, createHashMap];
    if ( _presets isNotEqualTo (_baseGroup getOrDefault ["presets", []]) || { (_group get "coef") isNotEqualTo (_baseGroup getOrDefault ["coef", 1]) } ) then {
        _changes set [_effect, createHashMapFromArray [["presets", _presets], ["coef", _group get "coef"]]];
    };
} forEach (_settings getOrDefault ["effects", createHashMap]);

if ( count _changes isEqualTo 0 ) exitWith { _base };

private _name = format ["storm_dev_editor_%1", GVAR(editor_counter)];
if !( [_name, _base, _changes, _settings getOrDefault ["name", ""]] call EFUNC(core,addStormPreset) ) exitWith { "" };
_name
