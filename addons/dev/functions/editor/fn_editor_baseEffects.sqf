#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The effects of a storm as the editor keeps them: every loaded effect with its effect presets and its coefficient. Effects that the
* storm doesn't use have no effect presets.
*
* Notes:
* - The storm is read without modifiers.
* - An effect with inEveryStorm = 1 has its default preset in a storm that doesn't name its property, as the storm itself will have.
*
* Arguments:
* 0: Storm, or its values as from storm_core_fnc_readClass <STRING|HASHMAP>
*
* Return Value:
* Effect, as in CfgStorm_Effects -> HashMap with "presets" (names as in the config), "coef", and "values": effect preset in lower case ->
* entries that the storm changes, like fog_viewDistance <HASHMAP>
*
* Example:
* ["Sandstorm"] call storm_dev_fnc_editor_baseEffects
*
* Public: No
*/

params [ ["_storm", "", ["", createHashMap]] ];

if ( _storm isEqualType "" ) then { _storm = ["CfgStorms", _storm] call EFUNC(core,loadClass) };
// the names of the effect presets as in the config, so a comparison with the base storm doesn't depend on how they were written
private _storm = [_storm, format ["Storm '%1'", _storm getOrDefault ["classname", ""]]] call EFUNC(core,checkStorm);
private _properties = [] call EFUNC(core,getProperties);

// one effect preset with the entries that the storm changes. Adds to _presets and _values
private _fnc_single = {
    params ["_level", "_property", "_definition"];
    private _start = _property + "_";
    private _changes = createHashMap;
    {
        if ( (_x find _start) isNotEqualTo 0 || { _x isEqualTo (_start + "coef") } || { _x in _properties } ) then { continue };
        _changes set [_x select [count _start], _y];
    } forEach _level;

    private _preset = _level getOrDefault [_property, ""];
    if ( _preset isEqualTo "" && { count _changes > 0 } ) then { _preset = _definition getOrDefault ["defaultpreset", ""] };
    if ( _preset isEqualTo "" ) exitWith {};
    _presets pushBack _preset;
    if ( count _changes > 0 ) then { _values set [toLowerANSI _preset, _changes] };
};

private _effects = createHashMap;
{
    private _definition = ["CfgStorm_Effects", configName _x] call EFUNC(core,loadClass);
    private _property = toLowerANSI (_definition getOrDefault ["property", ""]);
    private _types = _definition getOrDefault ["types", []];
    private _presets = [];
    private _values = createHashMap;
    // an effect that every storm uses: a storm that doesn't name the property has the default preset, as in
    // storm_core_fnc_getStormSlots. "" and {} are in the storm, so they take it out
    private _default = _definition getOrDefault ["defaultpreset", ""];
    private _isDefault = (_definition getOrDefault ["ineverystorm", 0]) isEqualTo 1
        && { _default isNotEqualTo "" }
        && { _types isEqualTo [] }
        && { !(_property in _storm) };

    switch ( true ) do {
        case ( _types isNotEqualTo [] ): {
            private _level = _storm getOrDefault [_property, createHashMap];
            { [_level, toLowerANSI _x, _definition] call _fnc_single } forEach _types;
        };
        case ( (_definition getOrDefault ["stackable", 0]) isEqualTo 1 ): { _presets = +(_storm getOrDefault [_property, [[], [_default]] select _isDefault]) };
        default {
            [_storm, _property, _definition] call _fnc_single;
            if ( _isDefault && { _presets isEqualTo [] } ) then { _presets pushBack _default };
        };
    };

    _effects set [configName _x, createHashMapFromArray [
        ["presets", _presets],
        ["coef", _storm getOrDefault [_property + "_coef", 1]],
        ["values", _values]
    ]];
} forEach ("true" configClasses (configFile >> "CfgStorm_Effects"));

_effects
