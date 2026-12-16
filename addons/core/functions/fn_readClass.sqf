#include "..\script_component.hpp"

/*
* Author: Zorn
* Reads a config class into a HashMap, including inherited values and sub classes.
*
* Notes:
* - Classes imported in description.ext need no special handling: the engine copies the inherited values into them.
*
* Arguments:
* 0: Class <CONFIG>
*
* Return Value:
* Values, the keys are lower case. Sub classes are HashMaps as well <HASHMAP>
*
* Example:
* [configFile >> "CfgStorm_Presets" >> "storm_presets_SnowStorm"] call storm_core_fnc_readClass
*
* Public: No
*/

params [ ["_class", configNull, [configNull]] ];

// start with the values of the parent, then overwrite them with the own ones
private _parent = inheritsFrom _class;
private _values = if ( isNull _parent ) then { createHashMap } else { [_parent] call FUNC(readClass) };

{
    private _value = if ( isClass _x ) then { [_x] call FUNC(readClass) } else { [_x] call FUNC(readValue) };
    _values set [toLowerANSI configName _x, _value];
} forEach configProperties [_class, "true", false];

_values
