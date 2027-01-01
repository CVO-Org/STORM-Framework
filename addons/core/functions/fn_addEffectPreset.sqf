#include "..\script_component.hpp"

/*
* Author: Zorn
* Server or editor: adds an effect preset that isn't in any config, for example from an Eden module. It can be used like the others
* in storm_core_fnc_request. Other machines get the values with the storm that uses it.
*
* Notes:
* - A preset can't be changed or replaced afterwards, because a storm may already use it.
* - The list of these presets is public, so a Zeus on another machine can choose them.
* - Each value is checked against the definition of its entry in CfgStorm_Effects >> <effect> >> entries: type and limits, see
*   storm_core_fnc_checkEntry. A value that doesn't fit is ignored with a log line, the preset to start from counts.
* - Entries without a definition can't be changed, like "effect", "slot" and "scope", and neither can entries with fixed = 1.
* - An entry that the preset to start from doesn't have is ignored too: a blur value does nothing on a colour correction.
*   The name is also the display name.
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
* ["myFog", "storm_fx_weather_fog_Even_350", createHashMapFromArray [["visibility", 200]]] call storm_core_fnc_addEffectPreset
*
* Public: Yes
*/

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

private _effect = _baseValues getOrDefault ["effect", ""];

private _values = +_baseValues;
{
    private _problem = switch ( true ) do {
        case ( !(_x isEqualType "") ): { "the name of an entry is a text" };
        case ( !(toLowerANSI _x in _baseValues) ): { format ["'%1' has no such entry", _base] };
        default { [_effect, _x, _y] call FUNC(checkEntry) };
    };
    if ( _problem isNotEqualTo "" ) then {
        WARNING_3("Effect preset '%1': '%2' is ignored because %3",_name,_x,_problem);
        continue
    };
    _values set [toLowerANSI _x, _y];
} forEach _changes;

_values set ["classname", _name];
_values set ["displayname", _name];
_values set ["scope", 2];
// the preset it starts from, for storm_dev_fnc_editor_exportPreset
_values set ["addedfrom", _baseValues getOrDefault ["classname", _base]];

if ( isNil QGVAR(addedPresets) ) then { GVAR(addedPresets) = createHashMap };
GVAR(addedPresets) set [toLowerANSI _name, _values];

if ( !is3DEN ) then {
    publicVariable QGVAR(addedPresets);
    INFO_2("Effect preset '%1' added - starts from '%2'",_name,_base);
};

true
