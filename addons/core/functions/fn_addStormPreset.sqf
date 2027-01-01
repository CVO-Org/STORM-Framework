#include "..\script_component.hpp"

/*
* Author: Zorn
* Server or editor: adds a storm preset that isn't in any config, for example from the preset editor. It can be used like the others
* in storm_core_fnc_request. The counterpart of storm_core_fnc_addEffectPreset for storms.
*
* Notes:
* - A preset can't be changed or replaced afterwards, because a storm may already use it. The name can't be used again.
* - Per effect it can replace the effect presets, the coef or both. Effects that aren't in the storm to start from are added,
*   an empty list of presets takes an effect out.
* - What can't be used is skipped with a log line, the rest still works: effects that aren't loaded, effect presets that are unknown,
*   a base class or belong to another effect, a coef that isn't a number from 0 to 2.
* - Only the server reads storm presets. The list is public anyway, so a Zeus on another machine can choose them.
*
* Arguments:
* 0: Name, like a class name: letters, numbers and _ <STRING>
* 1: Storm preset to start from, also a base class. Not case-sensitive <STRING>
* 2: Changes per effect: effect -> HashMap with "presets" (array of effect presets) and/or "coef" (number) <HASHMAP>
* 3: Display name, empty for the name <STRING> (default: "")
*
* Return Value:
* Preset was added. Otherwise there is a log line with the reason <BOOL>
*
* Example:
* ["myStorm", "storm_presets_Sandstorm", createHashMapFromArray [
*     ["fog", createHashMapFromArray [["presets", ["storm_fx_weather_fog_Even_130"]]]],
*     ["ai_skill", createHashMapFromArray [["coef", 0.5]]]
* ], "My storm"] call storm_core_fnc_addStormPreset
*
* Public: Yes
*/

#define COEF_MAX 2

params [ ["_name", "", [""]], ["_base", "", [""]], ["_changes", createHashMap, [createHashMap]], ["_displayName", "", [""]] ];

if ( !isServer && { !is3DEN } ) exitWith {
    WARNING_1("Storm preset '%1' rejected: only the server can add presets",_name);
    false
};

if !( _name regexMatch "[a-z_][a-z0-9_]*/i" ) exitWith {
    WARNING_1("Storm preset '%1' rejected: the name can only have letters and numbers and _ and can't start with a number",_name);
    false
};

if ( count (["CfgStorm_Presets", _name] call FUNC(loadClass)) > 0 ) exitWith {
    WARNING_1("Storm preset '%1' rejected: there is already a preset with this name",_name);
    false
};

private _baseValues = ["CfgStorm_Presets", _base] call FUNC(loadClass);
if ( count _baseValues isEqualTo 0 ) exitWith {
    WARNING_2("Storm preset '%1' rejected: the preset to start from doesn't exist - '%2'",_name,_base);
    false
};

private _values = +_baseValues;
{
    if !( _x isEqualType "" && { _y isEqualType createHashMap } ) then {
        WARNING_3("Storm preset '%1': change '%2' is ignored because it has to be effect -> HashMap - %3",_name,_x,_y);
        continue
    };

    private _effect = ["CfgStorm_Effects", _x] call FUNC(loadClass);
    if ( count _effect isEqualTo 0 ) then {
        WARNING_2("Storm preset '%1': effect '%2' is ignored because it isn't loaded",_name,_x);
        continue
    };
    private _effectName = toLowerANSI (_effect get "classname");
    private _group = +(_values getOrDefault [_effectName, createHashMapFromArray [["presets", []], ["coef", 1]]]);

    if ( "presets" in _y ) then {
        private _presets = _y get "presets";
        if !( _presets isEqualType [] ) exitWith {
            WARNING_3("Storm preset '%1': the presets of '%2' are ignored because they have to be an array - %3",_name,_x,_presets);
        };

        private _fitting = [];
        {
            // logs the reason itself
            private _resolved = if ( _x isEqualType "" ) then { [_x] call FUNC(resolveEffectPreset) } else { [] };
            if ( _resolved isEqualTo [] ) then {
                WARNING_3("Storm preset '%1': effect preset '%2' of '%3' is ignored",_name,_x,_effectName);
                continue
            };
            if ( toLowerANSI (_resolved select 0) isNotEqualTo _effectName ) then {
                WARNING_4("Storm preset '%1': effect preset '%2' is ignored because it belongs to '%3' and not to '%4'",_name,_x,_resolved select 0,_effectName);
                continue
            };
            _fitting pushBack (_resolved select 2);
        } forEach _presets;
        _group set ["presets", _fitting];
    };

    if ( "coef" in _y ) then {
        private _coef = _y get "coef";
        if ( !(_coef isEqualType 0) || { !finite _coef } || { _coef < 0 } || { _coef > COEF_MAX } ) exitWith {
            WARNING_4("Storm preset '%1': coef of '%2' is ignored because it has to be a number from 0 to %3 - %4",_name,_x,COEF_MAX,_coef);
        };
        _group set ["coef", _coef];
    };

    _values set [_effectName, _group];
} forEach _changes;

if ( _displayName isEqualTo "" ) then { _displayName = _name };
_values set ["classname", _name];
_values set ["displayname", _displayName];
_values set ["scope", 2];
// the storm it starts from, for storm_dev_fnc_editor_exportPreset
_values set ["addedfrom", ((["CfgStorm_Presets", _base] call FUNC(loadClass)) getOrDefault ["classname", _base])];

if ( isNil QGVAR(addedStorms) ) then { GVAR(addedStorms) = createHashMap };
GVAR(addedStorms) set [toLowerANSI _name, _values];

if ( !is3DEN ) then {
    publicVariable QGVAR(addedStorms);
    INFO_2("Storm preset '%1' added - starts from '%2'",_name,_base);
};

true
