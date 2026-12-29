#include "..\script_component.hpp"

/*
* Author: Zorn
* Calculates the weather at an intensity: baseline + (preset value - baseline) * intensity.
* Only the humidity gets the value of the preset at any intensity: weak snow or sand covers wet ground as well, it just takes longer.
*
* Arguments:
* 0: Effect preset, see storm_core_fnc_getPreset <HASHMAP>
* 1: Intensity, 0..1 <NUMBER>
* 2: Baseline, see storm_fx_weather_fnc_takeBaseline <HASHMAP>
* 3: Values that are included even if the preset doesn't set them. They go back to the baseline <ARRAY> (default: [])
* 4: Temperature without the storm, see storm_fx_weather_fnc_getNaturalTemperature <ARRAY> (default: [])
*
* Return Value:
* Values like in storm_fx_weather_fnc_getCurrent and "temperature" (change in degrees Celsius), only those that the storm changes <HASHMAP>
*
* Example:
* [_preset, 0.5, _baseline] call storm_fx_weather_fnc_getTargets
*
* Public: No
*/

params ["_preset", "_intensity", "_baseline", ["_always", []], ["_natural", []]];

private _targets = createHashMap;

{
    private _key = _x;
    private _base = _baseline get _key;
    private _value = _preset getOrDefault [_key, ""];

    // the only one with limits
    if ( _key isEqualTo "temperature" && { ["temperature", "temperaturemax", "temperaturemin"] findIf { (_preset getOrDefault [_x, ""]) isEqualType 0 } > -1 } ) then {
        _targets set [_key, [_preset, _intensity, _natural] call FUNC(getTemperatureShift)];
        continue
    };

    if !( _value isEqualType 0 ) then {
        if ( _key in _always ) then { _targets set [_key, _base] };
        continue
    };

    if ( _key isEqualTo "wind" ) then {
        // the preset only has the speed. Without wind there is no direction to keep
        private _direction = [vectorNormalized _base, [sin windDir, cos windDir, 0]] select (vectorMagnitude _base < 0.1);
        private _difference = (_direction vectorMultiply _value) vectorDiff _base;
        _targets set [_key, _base vectorAdd (_difference vectorMultiply _intensity)];
        continue
    };

    if ( _key isEqualTo "humidity" ) then { _targets set [_key, [_base, _value] select (_intensity > 0)]; continue };

    _targets set [_key, _base + (_value - _base) * _intensity];
} forEach ["overcast", "rain", "gusts", "waves", "lightnings", "wind", "temperature", "humidity"];

_targets
