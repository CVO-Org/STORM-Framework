#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: onApply of the effect "fog". Starts a transition from the fog right now to the values of the preset.
*
* Notes:
* - storm_fx_weather_fog holds the running transition. The fog itself is set in storm_fx_weather_fnc_fogUpdate.
* - storm_fx_weather_fogBaseline is the fog from before the storm. It stays the same for the whole storm, and for some seconds
*   after it: the engine needs up to 2 seconds for a new fog, so until then fogParams is still the fog of the old storm.
*
* Arguments:
* 0: Slot ID <STRING>
* 1: Effect preset <STRING>
* 2: Intensity right now, 0..1 <NUMBER>
* 3: Target intensity, 0..1 <NUMBER>
* 4: Remaining duration in seconds <NUMBER>
*
* Return Value:
* None
*
* Example:
* ["fog", "storm_fx_weather_fog_Dynamic_40", 0, 0.8, 600] call storm_fx_weather_fnc_fogApply
*
* Public: No
*/

params ["", "_name", "", "_to", "_remaining"];

private _preset = ["CfgStorm_EffectPresets", _name] call EFUNC(core,getPreset);
private _running = !isNil QGVAR(fog);

if ( !_running && { isNil QGVAR(fogBaseline) } ) then { GVAR(fogBaseline) = fogParams };

// during a storm from the value that was set last
private _factor = if ( _running ) then { GVAR(fog) get "factor" } else { [] call FUNC(getFogFactor) };
private _start = if ( _running ) then { [CBA_missionTime, false] call FUNC(getFog) } else { [GVAR(fogBaseline), 1 / _factor] call FUNC(correctFog) };
private _altitude = if ( _running ) then { GVAR(fog) get "altitude" } else { ([] call FUNC(getPlayerAltitude)) max 0 };

GVAR(fog) = createHashMapFromArray [
    ["start",     _start],
    ["preset",    [_preset getOrDefault ["value", 0], _preset getOrDefault ["decay", 0], _preset getOrDefault ["base", 0]]],
    ["dynamic",   (_preset getOrDefault ["dynamic", 0]) isEqualTo 1],
    ["altitude",  _altitude],
    ["factor",    _factor],
    ["intensity", _to ^ (_preset getOrDefault ["curve", 1])],
    ["timeStart", CBA_missionTime],
    ["timeEnd",   CBA_missionTime + _remaining],
    ["nextSet",   0],
    ["arrived",   false]
];

if ( _remaining isEqualTo 0 ) then { 0 setFog ([] call FUNC(getFog)) };
