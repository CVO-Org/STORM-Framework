#include "..\script_component.hpp"

/*
* Author: Zorn
* Loads an effect, effect preset or storm including inherited values: from the mission first, then from the mods, then
* from those that were added by storm_core_fnc_addEffectPreset or storm_core_fnc_addStorm.
* Every read of these classes goes through here, so further sources can be added in one place.
* Doesn't check the scope and doesn't log. Use storm_core_fnc_getPreset for names that come from a user.
*
* Notes:
* - Effects are only looked up in the mods, because missions can't add effect types.
* - An effect preset of the mission replaces the one of a mod with the same name. A storm of the mission is laid over it, so a mission can
*   add a modifier or change a value with only that in its class.
* - All keys are lower case ("displayname"), because config names are not case-sensitive, but HashMap keys are.
* - The key "classname" holds the name as written in the config.
* - The result is cached and shared. Copy it (+_map) before changing anything.
*
* Arguments:
* 0: Root class, "CfgStorm_Effects", "CfgStorm_EffectPresets" or "CfgStorms" <STRING>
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

private _classes = _sources apply { _x >> _root >> _name } select { isClass _x };
if ( _classes isEqualTo [] ) exitWith {
    // the name is never one from a config, so the order of the sources doesn't matter. Not cached: a late joiner gets them later
    private _added = switch ( _root ) do {
        case "CfgStorm_EffectPresets": { missionNamespace getVariable [QGVAR(addedPresets), createHashMap] };
        case "CfgStorms": { missionNamespace getVariable [QGVAR(addedStorms), createHashMap] };
        default { createHashMap };
    };
    _added getOrDefault [toLowerANSI _name, createHashMap]
};

private _class = _classes select 0;
private _values = [_class, _root == "CfgStorms"] call FUNC(readClass);

if ( _root == "CfgStorms" ) then {
    reverse _classes;
    if ( count _classes > 1 ) then { _values = [[_classes select 0, true] call FUNC(readClass), _values] call FUNC(layStorm) };

    // HashMaps have no order, so every modifier gets its place in the config: the mod comes first, and in it the base classes
    private _modifiers = _values getOrDefault ["modifiers", createHashMap];
    private _index = 0;
    {
        private _parents = [];
        private _parent = _x >> "modifiers";
        while { isClass _parent } do {
            _parents pushBack _parent;
            _parent = inheritsFrom _parent;
        };
        reverse _parents;
        {
            {
                private _modifier = _modifiers get toLowerANSI configName _x;
                if ( "index" in _modifier ) then { continue };
                _modifier set ["index", _index];
                _modifier set ["classname", configName _x];
                _index = _index + 1;
            } forEach configProperties [_x, "isClass _x", false];
        } forEach _parents;
    } forEach _classes;
};
_values set ["classname", configName _class];

GVAR(classCache) set [_key, _values];

_values
