#include "..\script_component.hpp"

/*
* Author: Zorn
* Calculates by how much a storm changes the temperature: the change of the preset times the intensity, and then its limits.
*
* Notes:
* - The limits count fully at any intensity above 0, or weak snow would fall in the heat.
* - If both limits contradict each other, the lowest temperature wins.
*
* Arguments:
* 0: Effect preset, see storm_core_fnc_getPreset <HASHMAP>
* 1: Intensity, 0..1 <NUMBER>
* 2: Temperature without the storm, see storm_fx_weather_fnc_getNaturalTemperature. Without it, the limits don't count <ARRAY>
*
* Return Value:
* Change in degrees Celsius <NUMBER>
*
* Example:
* [_preset, 0.5, [26]] call storm_fx_weather_fnc_getTemperatureShift
*
* Public: No
*/

params ["_preset", "_intensity", ["_natural", []]];

private _change = _preset getOrDefault ["temperature", ""];
private _shift = if ( _change isEqualType 0 ) then { _change * _intensity } else { 0 };
if ( _intensity <= 0 || { _natural isEqualTo [] } ) exitWith { _shift };

_natural params ["_without"];
private _temperature = _without + _shift;

private _max = _preset getOrDefault ["temperaturemax", ""];
if ( _max isEqualType 0 ) then { _temperature = _temperature min _max };
private _min = _preset getOrDefault ["temperaturemin", ""];
if ( _min isEqualType 0 ) then { _temperature = _temperature max _min };

_temperature - _without
