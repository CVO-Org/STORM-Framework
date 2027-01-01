#include "..\script_component.hpp"

/*
* Author: Zorn
* Puts the input of the storm module together for core: the modifiers that are checked, then the effect presets from the lists as
* one unnamed modifier. So a chosen effect preset counts more than a modifier.
*
* Arguments:
* 0: Names of the modifiers <ARRAY>
* 1: Effect presets in the order of STORM_EFFECTS, "" for the one of the storm <ARRAY>
*
* Return Value:
* Modifiers, see storm_core_fnc_request <ARRAY>
*
* Example:
* [["Red"], ["", "myFog", "", ""]] call storm_modules_fnc_joinModifiers
*
* Public: No
*/

params ["_names", "_effectPresets"];

private _changes = createHashMap;
{
    private _effectPreset = _effectPresets select _forEachIndex;
    if ( _effectPreset isEqualTo "" ) then { continue };

    private _effect = ["CfgStorm_Effects", _x select 1] call EFUNC(core,loadClass);
    private _isList = (_effect getOrDefault ["stackable", 0]) isEqualTo 1;
    _changes set [_effect get "property", [_effectPreset, [_effectPreset]] select _isList];
} forEach STORM_EFFECTS;

if ( count _changes isEqualTo 0 ) exitWith { +_names };
_names + [_changes]
