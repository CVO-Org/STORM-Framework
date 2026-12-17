#include "..\script_component.hpp"

/*
* Author: Zorn
* Server or editor: adds an effect preset that isn't in any config, for example from an Eden module. It can be used like the others
* in storm_core_fnc_request. Other machines get the values with the storm that uses it.
*
* Notes:
* - A preset can't be changed or replaced afterwards, because a storm may already use it.
* - The list of these presets is public, so a Zeus on another machine can choose them.
* - A change is ignored with a log line if the preset to start from has no such entry, or if the value has another type than in the
*   mod's presets of this effect:
*   - weather: numbers, "" leaves the weather as it is
*   - fog and ai_skill: numbers
*   - others: number, string or array as in their CfgStorm.hpp. The content of an array isn't checked
* - "effect", "slot", "scope", "classname" and "displayname" can't be changed. The name is also the display name.
* - Limits like 0..1 aren't checked here. The Eden modules check them.
*
* Arguments:
* 0: Name, like a class name: letters, numbers and _ <STRING>
* 1: Effect preset to start from, also a base class. Not case-sensitive <STRING>
* 2: Values to change: entry -> value, like in the config <HASHMAP>
*
* Return Value:
* Preset was added. Otherwise there is a log line with the reason <BOOL>
*
* Example:
* ["myFog", "storm_fx_weather_fog_Static_30", createHashMapFromArray [["value", 0.4]]] call storm_core_fnc_addEffectPreset
*
* Public: Yes
*/

// they decide what the preset is and where it belongs
#define FIXED_ENTRIES ["effect", "slot", "scope", "classname", "displayname"]

params [ ["_name", "", [""]], ["_base", "", [""]], ["_changes", createHashMap, [createHashMap]] ];

if ( !isServer && { !is3DEN } ) exitWith {
    WARNING_1("Effect preset '%1' rejected: only the server can add presets",_name);
    false
};

if !( _name regexMatch "[a-z_][a-z0-9_]*/i" ) exitWith {
    WARNING_1("Effect preset '%1' rejected: the name can only have letters and numbers and _ and can't start with a number",_name);
    false
};

if ( count (["CfgStorm_EffectPresets", _name] call FUNC(loadClass)) > 0 ) exitWith {
    WARNING_1("Effect preset '%1' rejected: there is already a preset with this name",_name);
    false
};

private _baseValues = ["CfgStorm_EffectPresets", _base] call FUNC(loadClass);
if ( count _baseValues isEqualTo 0 ) exitWith {
    WARNING_2("Effect preset '%1' rejected: the preset to start from doesn't exist - '%2'",_name,_base);
    false
};

// the presets of the same effect in the mods, with base classes, and the one to start from: they show which types an entry can have
private _effect = _baseValues getOrDefault ["effect", ""];
private _examples = configProperties [configFile >> "CfgStorm_EffectPresets", "isClass _x", false] select { getText (_x >> "effect") == _effect };
_examples = _examples apply { ["CfgStorm_EffectPresets", configName _x] call FUNC(loadClass) };
_examples pushBack _baseValues;

private _values = +_baseValues;
{
    private _key = toLowerANSI _x;

    if ( _key in FIXED_ENTRIES ) then {
        WARNING_2("Effect preset '%1': '%2' is ignored because it can't be changed",_name,_x);
        continue
    };

    // a typo would otherwise do nothing without anybody noticing
    if !( _key in _baseValues ) then {
        WARNING_3("Effect preset '%1': '%2' is ignored because '%3' has no such entry",_name,_x,_base);
        continue
    };
    if ( !(_y isEqualTypeAny [0, "", []]) || { _y isEqualType 0 && { !finite _y } } ) then {
        WARNING_3("Effect preset '%1': '%2' is ignored because the value can't be used - %3",_name,_x,_y);
        continue
    };

    // "" often means "not set", so it says nothing about the type and is only allowed where it is used
    private _value = _y;
    private _known = _examples select { _key in _x } apply { _x get _key };
    private _set = _known select { _x isNotEqualTo "" };
    private _fits = if ( _value isEqualTo "" ) then { "" in _known } else { _set isEqualTo [] || { _set findIf { _x isEqualType _value } isNotEqualTo -1 } };
    if ( !_fits ) then {
        WARNING_3("Effect preset '%1': '%2' is ignored because the value has the wrong type - %3",_name,_x,_value);
        continue
    };
    _values set [_key, _value];
} forEach _changes;

_values set ["classname", _name];
_values set ["displayname", _name];
_values set ["scope", 2];

if ( isNil QGVAR(addedPresets) ) then { GVAR(addedPresets) = createHashMap };
GVAR(addedPresets) set [toLowerANSI _name, _values];

if ( !is3DEN ) then {
    publicVariable QGVAR(addedPresets);
    INFO_2("Effect preset '%1' added - starts from '%2'",_name,_base);
};

true
