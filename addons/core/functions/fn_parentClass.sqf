#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns the class that a config class inherits from.
*
* Notes:
* - "import <class> from <root class>;" in description.ext copies a class from the mod into the mission config.
*   If the copy has lost its parent, the parent of the original in the mod is returned.
* - A mission class that has the same name, but different values, replaces the one from the mod and gets nothing from it.
*
* Arguments:
* 0: Class <CONFIG>
*
* Return Value:
* Parent, configNull if there is none <CONFIG>
*
* Example:
* [missionConfigFile >> "CfgStorm_Presets" >> "storm_presets_SnowStorm"] call storm_core_fnc_parentClass
*
* Public: No
*/

params [ ["_class", configNull, [configNull]] ];

private _parent = inheritsFrom _class;
if ( !isNull _parent ) exitWith { _parent };

private _path = configHierarchy _class;
if ( (_path param [0, configNull]) isNotEqualTo missionConfigFile ) exitWith { configNull };

// same path in the mod
private _original = configFile;
{
    _original = _original >> configName _x;
} forEach (_path select [1]);

if ( isClass _original && { [_class, _original] call FUNC(isCopy) } ) exitWith { inheritsFrom _original };

configNull
