#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns a storm with its modifiers applied. Everything that can't be used is skipped with a log line, the rest still works.
*
* Notes:
* - Modifiers are laid over the storm in the given order, so the last one wins where two change the same thing.
* - The coefficient of a modifier counts for the effects whose effect presets it names, also for a single type of postProcessing.
*   It is multiplied with the coefficient of the effect, and the result is at most 1.5. It doesn't change parameters like
*   fog_viewDistance.
* - The result has the shape of a storm in the config, with the keys in lower case. It is a copy, so it can be changed.
*
* Arguments:
* 0: Storm, not case-sensitive <STRING>
* 1: Modifiers: name, [name, coefficient] or a HashMap with the properties of an unnamed one <ARRAY> (default: [])
*
* Return Value:
* Storm. Empty if it is unknown or a base class <HASHMAP>
*
* Example:
* ["Sandstorm", ["Red", ["Thunder", 0.5], createHashMapFromArray [["fog_viewDistance", 60]]]] call storm_core_fnc_getStorm
*
* Public: Yes
*/

params [ ["_name", "", [""]], ["_modifiers", [], [[]]] ];

// logs the reason itself
private _class = ["CfgStorms", _name] call FUNC(getPreset);
if ( count _class isEqualTo 0 ) exitWith { createHashMap };

private _label = format ["Storm '%1'", _class get "classname"];
private _storm = [_class, _label] call FUNC(checkStorm);
{
    if ( _x in _class ) then { _storm set [_x, _class get _x] };
} forEach STORM_META;
_storm = +_storm;

private _properties = [] call FUNC(getProperties);
private _available = _storm getOrDefault ["modifiers", createHashMap];

// "property" or "property/type" -> coefficient of the last modifier that names its effect preset
private _coefs = createHashMap;

{
    private _values = _x;
    private _coef = 1;
    private _modifierLabel = _label + ", unnamed modifier";

    if !( _x isEqualType createHashMap ) then {
        private _element = if ( _x isEqualType [] ) then { _x } else { [_x] };
        private _modifier = _element param [0, 0];
        _coef = _element param [1, 1];

        if ( !(_modifier isEqualType "") || { !(_coef isEqualType 0) } || { !finite _coef } ) then {
            WARNING_2("%1: a modifier is skipped because it has to be a name, [name, coefficient] or a HashMap - got %2",_label,_x);
            continue
        };

        _values = _available getOrDefault [toLowerANSI _modifier, ""];
        if !( _values isEqualType createHashMap ) then {
            WARNING_2("%1: modifier '%2' is skipped because the storm doesn't have it",_label,_modifier);
            continue
        };

        if ( _coef < 0 || { _coef > COEF_MAX } ) then {
            WARNING_3("%1: the coefficient of modifier '%2' has to be from 0 to 1.5 - got %3, the limit is used",_label,_modifier,_coef);
            _coef = _coef max 0 min COEF_MAX;
        };
        _modifierLabel = format ["%1, modifier '%2'", _label, _modifier];
    };

    private _changes = [_values, _modifierLabel] call FUNC(checkStorm);
    _storm = [_storm, _changes] call FUNC(layStorm);

    {
        if !( _x in _properties ) then { continue };
        if !( _y isEqualType createHashMap ) then { _coefs set [_x, _coef]; continue };

        private _property = _x;
        // the types have a text, and so may a changed entry of one
        private _types = ((["CfgStorm_Effects", _properties get _x] call FUNC(loadClass)) get "types") apply { toLowerANSI _x };
        { if ( _x in _types ) then { _coefs set [_property + "/" + _x, _coef] } } forEach keys _y;
    } forEach _changes;
} forEach _modifiers;

{
    (_x splitString "/") params ["_property", ["_type", ""]];
    private _values = [_storm get _property, _storm] select (_type isEqualTo "");
    private _key = ([_type, _property] select (_type isEqualTo "")) + "_coef";
    _values set [_key, ((_values getOrDefault [_key, 1]) * _y) min COEF_MAX];
} forEach _coefs;

_storm
