#include "..\script_component.hpp"

/*
* Author: Zorn
* Lists all usable storm presets or effect presets: those of the mission first, then those of the mods, then the presets
* that were added by storm_core_fnc_addEffectPreset or storm_core_fnc_addStormPreset.
* Every name appears once and base classes (scope is not 2) are left out.
*
* Arguments:
* 0: Root class, "CfgStorm_EffectPresets" or "CfgStorm_Presets" <STRING>
*
* Return Value:
* [class name, display name] per preset. Without a display name it is the class name <ARRAY>
*
* Example:
* ["CfgStorm_Presets"] call storm_core_fnc_listPresets
*
* Public: Yes
*/

params [ ["_root", "", [""]] ];

private _seen = [];
private _presets = [];

{
    private _name = configName _x;

    // the mission comes first, so a mod class with the same name is replaced
    if ( (_seen pushBackUnique toLowerANSI _name) isEqualTo -1 ) then { continue };

    private _preset = [_root, _name] call FUNC(loadClass);
    if ( (_preset getOrDefault ["scope", 0]) isNotEqualTo 2 ) then { continue };

    private _displayName = _preset getOrDefault ["displayname", ""];
    if ( _displayName isEqualTo "" ) then { _displayName = _name };

    _presets pushBack [_name, _displayName];
} forEach (
    configProperties [missionConfigFile >> _root, "isClass _x", false]
    + configProperties [configFile >> _root, "isClass _x", false]
);

private _variable = switch ( _root ) do {
    case "CfgStorm_EffectPresets": { QGVAR(addedPresets) };
    case "CfgStorm_Presets": { QGVAR(addedStorms) };
    default { "" };
};
if ( _variable isNotEqualTo "" && { !isNil _variable } ) then {
    private _added = values (missionNamespace getVariable _variable) apply { [_x get "classname", _x get "displayname"] };
    _added sort true;
    _presets append _added;
};

_presets
