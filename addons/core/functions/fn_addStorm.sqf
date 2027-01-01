#include "..\script_component.hpp"

/*
* Author: Zorn
* Server or editor: adds a storm that isn't in any config, for example from the storm editor. It can be used like the others in
* storm_core_fnc_request. The counterpart of storm_core_fnc_addEffectPreset for storms.
*
* Notes:
* - A storm can't be changed or replaced afterwards, because it may already run. The name can't be used again.
* - The changes are the same as in an unnamed modifier, see storm_core_fnc_request: properties like in the config. What can't be used is
*   skipped with a log line, the rest still works.
* - It has the modifiers of the storm to start from.
* - Only the server reads storms. The list is public anyway, so a Zeus on another machine can choose them.
*
* Arguments:
* 0: Name, like a class name: letters, numbers and _ <STRING>
* 1: Storm to start from, also a base class. Not case-sensitive <STRING>
* 2: Changes: property -> value, like in the config <HASHMAP>
* 3: Display name, empty for the name <STRING> (default: "")
*
* Return Value:
* Storm was added. Otherwise there is a log line with the reason <BOOL>
*
* Example:
* ["myStorm", "Sandstorm", createHashMapFromArray [["fog_viewDistance", 130], ["ai_skill_coef", 0.5]], "My storm"] call storm_core_fnc_addStorm
*
* Public: Yes
*/

params [ ["_name", "", [""]], ["_base", "", [""]], ["_changes", createHashMap, [createHashMap]], ["_displayName", "", [""]] ];

if ( !isServer && { !is3DEN } ) exitWith {
    WARNING_1("Storm '%1' rejected: only the server can add storms",_name);
    false
};

if !( _name regexMatch "[a-z_][a-z0-9_]*/i" ) exitWith {
    WARNING_1("Storm '%1' rejected: the name can only have letters and numbers and _ and can't start with a number",_name);
    false
};

if ( count (["CfgStorms", _name] call FUNC(loadClass)) > 0 ) exitWith {
    WARNING_1("Storm '%1' rejected: there is already a storm with this name",_name);
    false
};

private _baseValues = ["CfgStorms", _base] call FUNC(loadClass);
if ( count _baseValues isEqualTo 0 ) exitWith {
    WARNING_2("Storm '%1' rejected: the storm to start from doesn't exist - '%2'",_name,_base);
    false
};

private _values = [_baseValues, [_changes, format ["Storm '%1'", _name]] call FUNC(checkStorm)] call FUNC(layStorm);

if ( _displayName isEqualTo "" ) then { _displayName = _name };
_values set ["classname", _name];
_values set ["displayname", _displayName];
_values set ["scope", 2];
// the storm it starts from, for the export of the editor
_values set ["addedfrom", _baseValues getOrDefault ["classname", _base]];

if ( isNil QGVAR(addedStorms) ) then { GVAR(addedStorms) = createHashMap };
GVAR(addedStorms) set [toLowerANSI _name, _values];

if ( !is3DEN ) then {
    publicVariable QGVAR(addedStorms);
    INFO_2("Storm '%1' added - starts from '%2'",_name,_base);
};

true
