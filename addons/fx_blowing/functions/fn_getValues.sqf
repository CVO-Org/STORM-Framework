#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns all values of an effect preset of one of the two effects. Values that a preset of a mission leaves out come from the base class.
*
* Arguments:
* 0: Effect preset, not case-sensitive <STRING>
* 1: Kind of cloud, its values are laid over those of the preset. Only plumes have kinds <STRING> (default: "", none)
*
* Return Value:
* Values, empty if the preset is unknown, a base class or belongs to another effect <HASHMAP>
*
* Example:
* ["storm_sfx_blowing_SandPlumes", "high"] call storm_sfx_blowing_fnc_getValues
*
* Public: No
*/

params ["_name", ["_kind", ""]];

// logs the reason itself
private _preset = ["CfgStorm_EffectPresets", _name] call EFUNC(core,getPreset);
if ( count _preset isEqualTo 0 ) exitWith { createHashMap };

private _base = switch ( toLowerANSI (_preset getOrDefault ["effect", ""]) ) do {
    case EFFECT_STREAMERS: { QGVAR(base) };
    case EFFECT_PLUMES:    { QGVAR(base_plumes) };
    default                { "" };
};
if ( _base isEqualTo "" ) exitWith {
    WARNING_1("Effect preset '%1' rejected: it doesn't belong to the effects 'blowing' and 'plumes'",_name);
    createHashMap
};

private _values = +(["CfgStorm_EffectPresets", _base] call EFUNC(core,loadClass));
_values merge [_preset, true];

// the game stops with a popup if setParticleClass gets an unknown class
private _cloudlets = [_values get "cloudlet"];
{ _cloudlets pushBack (_y getOrDefault ["cloudlet", _values get "cloudlet"]) } forEach (_values getOrDefault ["kinds", createHashMap]);
private _missing = _cloudlets findIf { !isClass (configFile >> "CfgCloudlets" >> _x) };
if ( _missing >= 0 ) exitWith {
    ERROR_2("Effect preset '%1': there is no class '%2' in CfgCloudlets of any loaded mod",_name,_cloudlets select _missing);
    createHashMap
};

// without models there is nothing to lay along the wind
if ( _base isEqualTo QGVAR(base) && { getArray (configFile >> "CfgCloudlets" >> _cloudlets select 0 >> QGVAR(shapes)) isEqualTo [] } ) exitWith {
    ERROR_2("Effect preset '%1': the class '%2' in CfgCloudlets has no models for streaks",_name,_cloudlets select 0);
    createHashMap
};

if ( _kind isNotEqualTo "" ) then { _values merge [(_values get "kinds") getOrDefault [_kind, createHashMap], true] };

_values
