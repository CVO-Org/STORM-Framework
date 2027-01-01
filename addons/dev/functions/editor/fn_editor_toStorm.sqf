#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Translates effects of the editor into the properties of a storm, as in CfgStorms. Only what differs from the base storm.
*
* Notes:
* - A changed value of a single effect preset is an entry of the storm, like fog_viewDistance. In a list the storm can't change
*   values, so there it needs an effect preset of its own.
*
* Arguments:
* 0: Base storm <STRING>
* 1: Effects: effect -> HashMap with "presets" and "coef" <HASHMAP>
* 2: Changed values: effect preset in lower case -> HashMap with entry -> value <HASHMAP>
* 3: Own effect presets for those in lists: effect preset in lower case -> name <HASHMAP>
*
* Return Value:
* Property -> value, a class is a HashMap <HASHMAP>
*
* Example:
* ["Sandstorm", _effects, _values, createHashMap] call storm_dev_fnc_editor_toStorm
*
* Public: No
*/

params ["_base", "_effects", "_values", "_names"];

private _baseEffects = [_base] call FUNC(editor_baseEffects);
private _storm = createHashMap;

// one effect preset with its changed values
private _fnc_single = {
    params ["_level", "_property", "_preset", "_basePreset"];
    if ( _preset != _basePreset ) then { _level set [_property, _preset] };
    if ( _preset isEqualTo "" ) exitWith {};
    {
        // the entry as written in the definition
        private _definition = configFile >> "CfgStorm_Effects" >> _effect >> "entries" >> _x;
        _level set [format ["%1_%2", _property, [_x, configName _definition] select (isClass _definition)], _y];
    } forEach (_values getOrDefault [toLowerANSI _preset, createHashMap]);
};

{
    private _effect = _x;
    private _definition = ["CfgStorm_Effects", _effect] call EFUNC(core,loadClass);
    private _property = _definition getOrDefault ["property", ""];
    if ( _property isEqualTo "" ) then { continue };

    private _types = _definition getOrDefault ["types", []];
    private _presets = _y get "presets";
    private _basePresets = (_baseEffects get _effect) get "presets";
    if ( (_y get "coef") isNotEqualTo ((_baseEffects get _effect) get "coef") ) then { _storm set [_property + "_coef", _y get "coef"] };

    switch ( true ) do {
        case ( _types isNotEqualTo [] ): {
            private _class = createHashMap;
            {
                private _type = _x;
                private _fnc_ofType = { _this select { ([_effect, _x] call FUNC(editor_presetType)) isEqualTo _type } param [0, ""] };
                [_class, _type, _presets call _fnc_ofType, _basePresets call _fnc_ofType] call _fnc_single;
            } forEach _types;
            if ( count _class > 0 ) then { _storm set [_property, _class] };
        };
        case ( (_definition getOrDefault ["stackable", 0]) isEqualTo 1 ): {
            private _list = _presets apply { _names getOrDefault [toLowerANSI _x, _x] };
            if ( _list isNotEqualTo _basePresets ) then { _storm set [_property, _list] };
        };
        default { [_storm, _property, _presets param [0, ""], _basePresets param [0, ""]] call _fnc_single };
    };
} forEach _effects;

_storm
