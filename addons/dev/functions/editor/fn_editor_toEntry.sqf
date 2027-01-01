#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The storm of the dialog as an entry of the library. The same array is the editor text, so it only holds numbers, texts and arrays,
* which parseSimpleArray can read back.
*
* Notes:
* - Only what differs from the base storm is kept: effects whose presets, coef or values differ, and the changed values of the
*   presets that the storm uses. Later fixes of the base storm still reach the entry.
* - Format: [version, name, base storm, [[effect, presets, coef], ...], [[preset, [[entry, value], ...]], ...], saved]
*
* Arguments:
* None
*
* Return Value:
* Entry <ARRAY>
*
* Example:
* [] call storm_dev_fnc_editor_toEntry
*
* Public: No
*/

private _settings = uiNamespace getVariable [EDITOR_SETTINGS, createHashMap];
private _base = _settings getOrDefault ["base", ""];
private _baseEffects = [_base] call FUNC(editor_baseEffects);
private _values = _settings getOrDefault ["values", createHashMap];

private _effects = [];
private _used = [];
{
    private _baseGroup = _baseEffects getOrDefault [_x, createHashMap];
    private _presets = _y get "presets";
    private _coef = _y get "coef";
    _used append _presets;
    // also with only changed values: the storm has to name the presets with the changes
    private _hasValues = _presets findIf { count (_values getOrDefault [toLowerANSI _x, createHashMap]) > 0 } isNotEqualTo -1;
    if ( _hasValues || { _presets isNotEqualTo (_baseGroup getOrDefault ["presets", []]) } || { _coef isNotEqualTo (_baseGroup getOrDefault ["coef", 1]) } ) then {
        _effects pushBack [_x, +_presets, _coef];
    };
} forEach (_settings getOrDefault ["effects", createHashMap]);
_effects sort true;

private _changed = [];
{
    private _preset = _x;
    private _changes = _values getOrDefault [toLowerANSI _preset, createHashMap];
    if ( count _changes isEqualTo 0 ) then { continue };
    private _pairs = keys _changes apply { [_x, _changes get _x] };
    _pairs sort true;
    _changed pushBack [_preset, _pairs];
} forEach (_used arrayIntersect _used);
_changed sort true;

systemTime params ["_year", "_month", "_day", "_hour", "_minute"];
private _pad = { [str _this, "0" + str _this] select (_this < 10) };
private _saved = format ["%1-%2-%3 %4:%5", _year, _month call _pad, _day call _pad, _hour call _pad, _minute call _pad];

[LIBRARY_VERSION, _settings getOrDefault ["name", ""], _base, _effects, _changed, _saved]
