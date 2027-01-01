#include "..\script_component.hpp"

/*
* Author: Zorn
* Makes an effect preset from another one for a storm that changes single entries, like fog_viewDistance = 30.
* Its name is made from the values, so the same values always give the same preset.
*
* Notes:
* - The values have to be checked before, see storm_core_fnc_checkStorm. An entry that the preset doesn't have is skipped with a log line.
* - It is stored like the presets of storm_core_fnc_addEffectPreset, so the other machines get its values with the state of the storm.
*   storm_core_fnc_listPresets leaves it out.
*
* Arguments:
* 0: Effect preset <STRING>
* 1: Changed entries: entry in lower case -> value <HASHMAP>
*
* Return Value:
* Name of the new effect preset <STRING>
*
* Example:
* ["storm_fx_fog_Default", createHashMapFromArray [["viewdistance", 30]]] call storm_core_fnc_derivePreset
*
* Public: No
*/

params ["_base", "_changes"];

private _baseValues = ["CfgStorm_EffectPresets", _base] call FUNC(loadClass);

// HashMaps have no fixed order
private _entries = keys _changes;
_entries sort true;
_entries = _entries select {
    if !( _x in _baseValues ) then { WARNING_2("Effect preset '%1': '%2' is skipped because the preset has no such entry",_base,_x) };
    _x in _baseValues
};
if ( _entries isEqualTo [] ) exitWith { _base };

_base = _baseValues get "classname";
private _name = format ["%1(%2)", _base, (_entries apply { format ["%1=%2", _x, _changes get _x] }) joinString ","];

if ( isNil QGVAR(addedPresets) ) then { GVAR(addedPresets) = createHashMap };
private _key = toLowerANSI _name;

// in the editor, the preset it is made from can change
if ( !is3DEN && { _key in GVAR(addedPresets) } ) exitWith { _name };

private _values = +_baseValues;
{ _values set [_x, _changes get _x] } forEach _entries;
_values set ["classname", _name];
_values set ["displayname", _name];
_values set ["scope", 2];
_values set ["addedfrom", _base];
_values set ["derived", true];

GVAR(addedPresets) set [_key, _values];

_name
