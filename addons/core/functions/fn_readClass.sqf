#include "..\script_component.hpp"

/*
* Author: Zorn
* Reads a config class into a HashMap, including inherited values and sub classes.
*
* Notes:
* - Classes imported in description.ext need no special handling: the engine copies the inherited values into them.
* - In a storm, a class that names an effect preset doesn't inherit changed entries of the old one, see storm_core_fnc_dropEntries.
*
* Arguments:
* 0: Class <CONFIG>
* 1: It is a storm or a part of one <BOOL> (default: false)
*
* Return Value:
* Values, the keys are lower case. Sub classes are HashMaps as well <HASHMAP>
*
* Example:
* [configFile >> "CfgStorms" >> "Snowstorm", true] call storm_core_fnc_readClass
*
* Public: No
*/

params [ ["_class", configNull, [configNull]], ["_isStorm", false, [false]] ];

// start with the values of the parent, then overwrite them with the own ones
private _parent = inheritsFrom _class;
private _values = if ( isNull _parent ) then { createHashMap } else { [_parent, _isStorm] call FUNC(readClass) };

private _own = createHashMap;
{
    private _value = if ( isClass _x ) then { [_x, _isStorm] call FUNC(readClass) } else { [_x] call FUNC(readValue) };
    _own set [toLowerANSI configName _x, _value];
} forEach configProperties [_class, "true", false];

if ( _isStorm ) then { [_values, _own] call FUNC(dropEntries) };
_values merge [_own, true];

_values
