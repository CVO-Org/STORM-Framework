#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns the properties that a storm can have. Every effect names its own in CfgStorm_Effects >> <effect> >> property, so the
* effects of other mods work the same way.
*
* Notes:
* - What the property looks like is in the class of the effect, too:
*   - types[]: a class with one effect preset per type, like postProcessing
*   - stackable = 1: a list of effect presets, like particles[]
*   - otherwise: the name of one effect preset, like weather
* - The result is cached and shared.
*
* Arguments:
* None
*
* Return Value:
* Property in lower case -> effect <HASHMAP>
*
* Example:
* [] call storm_core_fnc_getProperties
*
* Public: No
*/

if ( isNil QGVAR(classCache) ) then { GVAR(classCache) = createHashMap };

private _cached = GVAR(classCache) get "properties";
if ( !isNil "_cached" ) exitWith { _cached };

private _properties = createHashMap;
{
    private _property = getText (_x >> "property");
    if ( _property isEqualTo "" ) then {
        WARNING_1("Effect '%1' can't be used in a storm: it has no 'property' entry",configName _x);
        continue
    };
    _properties set [toLowerANSI _property, configName _x];
} forEach configProperties [configFile >> "CfgStorm_Effects", "isClass _x"];

GVAR(classCache) set ["properties", _properties];

_properties
