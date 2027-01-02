#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns the slots of a storm with its modifiers. Everything that can't be used is skipped with a log line, the rest still works,
* see storm_core_fnc_getStorm. Of two effect presets for the same slot, the first one is used.
*
* Notes:
* - An empty result doesn't mean that the storm is valid. Check it with storm_core_fnc_getPreset first.
* - An effect with inEveryStorm = 1 is in every storm with its default preset and a coefficient of 1, unless the storm or a modifier
*   names its property: "" or {} takes it out, another effect preset replaces it. An effect preset that can't be used counts as not
*   named. <property>_coef and <property>_<entry> work as for every effect.
*
* Arguments:
* 0: Storm, not case-sensitive <STRING>
* 1: Modifiers, see storm_core_fnc_request <ARRAY> (default: [])
*
* Return Value:
* Slot ID -> [effect, effect preset, coef]. Empty if the storm was rejected or nothing in it can be used <HASHMAP>
*
* Example:
* ["Sandstorm", ["Red"]] call storm_core_fnc_getStormSlots
*
* Public: No
*/

params [ ["_name", "", [""]], ["_modifiers", [], [[]]] ];

private _slots = createHashMap;
private _storm = [_name, _modifiers] call FUNC(getStorm);
if ( count _storm isEqualTo 0 ) exitWith { _slots };

private _properties = [] call FUNC(getProperties);

private _fnc_add = {
    params ["_effectPreset", "_coef"];

    // logs the reason itself
    private _resolved = [_effectPreset] call FUNC(resolveEffectPreset);
    if ( _resolved isEqualTo [] ) exitWith {};
    _resolved params ["_effect", "_slot", "_effectPreset"];

    if ( _slot in _slots ) exitWith {
        WARNING_4("Storm '%1': slot '%2' is already used by '%3' - '%4' skipped",_name,_slot,(_slots get _slot) select 1,_effectPreset);
    };
    _slots set [_slot, [_effect, _effectPreset, _coef min COEF_MAX]];
};

// one effect preset, with the entries that the storm changes
private _fnc_addSingle = {
    params ["_values", "_property", "_effect", "_coef"];

    private _start = _property + "_";
    private _changes = createHashMap;
    {
        if ( (_x find _start) isNotEqualTo 0 || { _x isEqualTo (_start + "coef") } || { _x in _properties } ) then { continue };
        _changes set [_x select [count _start], _values get _x];
    } forEach keys _values;

    private _effectPreset = _values getOrDefault [_property, ""];
    if ( count _changes > 0 ) then {
        if ( _effectPreset isEqualTo "" ) then { _effectPreset = _effect getOrDefault ["defaultpreset", ""] };
        if ( _effectPreset isEqualTo "" ) exitWith {
            WARNING_3("Storm '%1': the entries %2 are skipped because there is no effect preset for '%3'",_name,keys _changes,_property);
        };
        _effectPreset = [_effectPreset, _changes] call FUNC(derivePreset);
    };
    if ( _effectPreset isEqualTo "" ) exitWith {};

    [_effectPreset, _coef * (_values getOrDefault [_start + "coef", 1])] call _fnc_add;
};

// HashMaps have no fixed order - sorted, so a slot that is used twice always goes to the same preset
private _sorted = keys _properties;
_sorted sort true;

{
    private _property = _x;
    private _effect = ["CfgStorm_Effects", _properties get _property] call FUNC(loadClass);
    private _types = _effect getOrDefault ["types", []];
    private _isList = (_effect getOrDefault ["stackable", 0]) isEqualTo 1;
    private _coef = _storm getOrDefault [_property + "_coef", 1];

    // an effect that every storm uses: a storm that doesn't name the property has the default preset. "" and {} are in the storm, so
    // they take it out
    private _default = _effect getOrDefault ["defaultpreset", ""];
    if ( !(_property in _storm) && { (_effect getOrDefault ["ineverystorm", 0]) isEqualTo 1 } && { _default isNotEqualTo "" } && { _types isEqualTo [] } ) then {
        _storm set [_property, [_default, [_default]] select _isList];
    };

    switch ( true ) do {
        case ( _types isNotEqualTo [] ): {
            private _values = _storm getOrDefault [_property, createHashMap];
            { [_values, toLowerANSI _x, _effect, _coef] call _fnc_addSingle } forEach _types;
        };
        case ( _isList ): {
            { [_x, _coef] call _fnc_add } forEach (_storm getOrDefault [_property, []]);
        };
        default { [_storm, _property, _effect, 1] call _fnc_addSingle };
    };
} forEach _sorted;

_slots
