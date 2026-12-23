#include "..\script_component.hpp"

/*
* Author: Zorn
* Loads an effect, effect preset or storm preset including inherited values: from the mission first, then from the mods, then
* from the presets that were added by storm_core_fnc_addEffectPreset or storm_core_fnc_addStormPreset.
* Every read of these classes goes through here, so further sources can be added in one place.
* Doesn't check the scope and doesn't log. Use storm_core_fnc_getPreset for presets that come from a user.
*
* Notes:
* - Effects are only looked up in the mods, because missions can't add effect types.
* - All keys are lower case ("displayname"), because config names are not case-sensitive, but HashMap keys are.
* - The key "classname" holds the name as written in the config.
* - The result is cached and shared. Copy it (+_map) before changing anything.
*
* Arguments:
* 0: Root class, "CfgStorm_Effects", "CfgStorm_EffectPresets" or "CfgStorm_Presets" <STRING>
* 1: Class name, not case-sensitive <STRING>
*
* Return Value:
* Values of the class, sub classes are HashMaps as well. Empty if the class doesn't exist <HASHMAP>
*
* Example:
* ["CfgStorm_Effects", "particle"] call storm_core_fnc_loadClass
*
* Public: Yes
*/

params [ ["_root", "", [""]], ["_name", "", [""]] ];

if ( _name isEqualTo "" ) exitWith { createHashMap };

// no caching in the editor, the mission config can change there
if ( isNil QGVAR(classCache) || { is3DEN } ) then { GVAR(classCache) = createHashMap };

private _key = toLowerANSI format [ "%1/%2", _root, _name ];
private _cached = GVAR(classCache) get _key;
if ( !isNil "_cached" ) exitWith { _cached };

private _sources = [missionConfigFile, configFile];
if ( _root == "CfgStorm_Effects" ) then { _sources = [configFile] };

private _index = _sources findIf { isClass (_x >> _root >> _name) };
if ( _index isEqualTo -1 ) exitWith {
    // the name is never one from a config, so the order of the sources doesn't matter. Not cached: a late joiner gets them later
    private _added = switch ( _root ) do {
        case "CfgStorm_EffectPresets": { missionNamespace getVariable [QGVAR(addedPresets), createHashMap] };
        case "CfgStorm_Presets": { missionNamespace getVariable [QGVAR(addedStorms), createHashMap] };
        default { createHashMap };
    };
    _added getOrDefault [toLowerANSI _name, createHashMap]
};

private _class = (_sources select _index) >> _root >> _name;
private _values = [_class] call FUNC(readClass);
_values set ["classname", configName _class];

GVAR(classCache) set [_key, _values];

_values
