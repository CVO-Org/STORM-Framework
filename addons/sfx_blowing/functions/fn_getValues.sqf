#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns all values of an effect preset. Values that a preset of a mission leaves out come from the base class.
*
* Arguments:
* 0: Effect preset, not case-sensitive <STRING>
*
* Return Value:
* Values, empty if the preset is unknown, a base class or belongs to another effect <HASHMAP>
*
* Example:
* ["storm_sfx_blowing_SandStreamers"] call storm_sfx_blowing_fnc_getValues
*
* Public: No
*/

params ["_name"];

// logs the reason itself
private _preset = ["CfgStorm_EffectPresets", _name] call EFUNC(core,getPreset);
if ( count _preset isEqualTo 0 ) exitWith { createHashMap };

if ( (_preset getOrDefault ["effect", ""]) != "blowing" ) exitWith {
    WARNING_1("Effect preset '%1' rejected: it doesn't belong to the effect 'blowing'",_name);
    createHashMap
};

private _values = +(["CfgStorm_EffectPresets", QGVAR(base)] call EFUNC(core,loadClass));
_values merge [_preset, true];

// the game stops with a popup if setParticleClass gets an unknown class, and without models there is nothing to lay along the wind
private _cloudlet = _values get "cloudlet";
if ( getArray (configFile >> "CfgCloudlets" >> _cloudlet >> QGVAR(shapes)) isEqualTo [] ) exitWith {
    ERROR_2("Effect preset '%1': there is no class '%2' with models for streaks in CfgCloudlets of any loaded mod",_name,_cloudlet);
    createHashMap
};

_values
