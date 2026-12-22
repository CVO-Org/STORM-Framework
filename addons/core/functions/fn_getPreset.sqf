#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns the values of a storm preset or effect preset. Unknown presets and base classes (scope is not 2) are rejected with a log line.
*
* Notes:
* - All keys are lower case ("displayname"). The key "classname" holds the name as written in the config.
* - The result is cached and shared. Copy it (+_preset) before changing anything.
*
* Arguments:
* 0: Root class, "CfgStorm_EffectPresets" or "CfgStorm_Presets" <STRING>
* 1: Class name, not case-sensitive <STRING>
*
* Return Value:
* Values of the preset, sub classes are HashMaps as well. Empty if the preset was rejected <HASHMAP>
*
* Example:
* ["CfgStorm_Presets", "storm_presets_SnowStorm"] call storm_core_fnc_getPreset
*
* Public: Yes
*/

params [ ["_root", "", [""]], ["_name", "", [""]] ];

private _preset = [_root, _name] call FUNC(loadClass);

if ( count _preset isEqualTo 0 ) exitWith {
    WARNING_2("Preset '%1' rejected: not found in %2 of the mission or any loaded mod",_name,_root);
    createHashMap
};

if ( (_preset getOrDefault ["scope", 0]) isNotEqualTo 2 ) exitWith {
    WARNING_2("Preset '%1' rejected: it is a base class in %2 - usable presets need scope = 2",_name,_root);
    createHashMap
};

_preset
