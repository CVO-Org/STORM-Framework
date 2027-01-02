#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns all values of an effect preset. Values that a preset of a mission leaves out come from the base class.
*
* Arguments:
* 0: Effect preset, not case-sensitive <STRING>
*
* Return Value:
* Values, empty if the preset is unknown, a base class, has no objects or belongs to another effect <HASHMAP>
*
* Example:
* ["storm_sfx_debris_Rocks"] call storm_sfx_debris_fnc_getValues
*
* Public: No
*/

params ["_name"];

// logs the reason itself
private _preset = ["CfgStorm_EffectPresets", _name] call EFUNC(core,getPreset);
if ( count _preset isEqualTo 0 ) exitWith { createHashMap };

if ( (_preset getOrDefault ["effect", ""]) != "debris" ) exitWith {
    WARNING_1("Effect preset '%1' rejected: it doesn't belong to the effect 'debris'",_name);
    createHashMap
};

private _values = +(["CfgStorm_EffectPresets", QGVAR(base)] call EFUNC(core,loadClass));
_values merge [_preset, true];

if ( (_values get "objects") isEqualTo [] ) exitWith {
    WARNING_1("Effect preset '%1' rejected: it has no objects",_name);
    createHashMap
};

_values
