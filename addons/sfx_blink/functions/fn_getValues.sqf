#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns all values of an effect preset. Values that a preset of a mission leaves out come from the base class.
*
* Arguments:
* 0: Effect preset, not case-sensitive <STRING>
*
* Return Value:
* Values. Those of the base class if the preset is unknown <HASHMAP>
*
* Example:
* ["storm_sfx_blink_Sand"] call storm_sfx_blink_fnc_getValues
*
* Public: No
*/

params ["_name"];

private _values = +(["CfgStorm_EffectPresets", QGVAR(base)] call EFUNC(core,loadClass));
_values merge [["CfgStorm_EffectPresets", _name] call EFUNC(core,getPreset), true];
_values
