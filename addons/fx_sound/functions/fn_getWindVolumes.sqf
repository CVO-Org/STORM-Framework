#include "..\script_component.hpp"

// light wind is quieter than its share of the full speed
#define WIND_POWER 1.3

/*
* Author: Zorn
* How loud the wind is at a wind speed. The limits and the volume are in the presets storm_fx_sound_AmbienceWind and
* storm_fx_sound_AmbienceHurricane.
*
* Arguments:
* 0: Wind speed in m/s <NUMBER>
*
* Return Value:
* Volume of the wind and of the roar of a strong storm <ARRAY>
*
* Example:
* [vectorMagnitude wind] call storm_fx_sound_fnc_getWindVolumes
*
* Public: No
*/

params ["_speed"];

private _wind = ["CfgStorm_EffectPresets", QGVAR(AmbienceWind)] call EFUNC(core,loadClass);
private _roar = ["CfgStorm_EffectPresets", QGVAR(AmbienceHurricane)] call EFUNC(core,loadClass);

[
    (_wind getOrDefault ["volume", 1]) * ([_wind, _speed] call EFUNC(core,getSignalIntensity)) ^ WIND_POWER,
    (_roar getOrDefault ["volume", 1]) * ([_roar, _speed] call EFUNC(core,getSignalIntensity))
]
