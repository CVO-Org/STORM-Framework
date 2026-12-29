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
* ["fog", "storm_fx_weather_fog_Layer_13", 0, 0.8, 600] call storm_fx_weather_fnc_fogApply
*
* Public: No
*/

params ["", "_name", "", "_to", "_remaining"];

private _preset = ["CfgStorm_EffectPresets", _name] call EFUNC(core,getPreset);
private _running = !isNil QGVAR(fog);

if ( !_running && { isNil QGVAR(fogBaseline) } ) then { GVAR(fogBaseline) = fogParams };

// during a storm from the value that was set last
private _start = if ( _running ) then { [] call FUNC(getFog) } else { GVAR(fogBaseline) };
private _altitude = if ( _running ) then { GVAR(fog) get "altitude" } else { ([] call FUNC(getPlayerAltitude)) max 0 };

private _halfHeight = _preset getOrDefault ["halfheight", 0];
private _decay = if ( _halfHeight > 0 ) then { ln 2 / _halfHeight } else { 0 };

GVAR(fog) = createHashMapFromArray [
    ["start",     _start],
    ["visibility", _preset getOrDefault ["visibility", 1000]],
    ["decay",      [_decay] call FUNC(getDecay)],
    // "" if the visibility counts where the players are
    ["fixedAltitude", _preset getOrDefault ["altitude", ""]],
    ["altitude",  _altitude],
    ["intensity", _to],
    ["timeStart", CBA_missionTime],
    ["timeEnd",   CBA_missionTime + _remaining],
    ["nextSet",   0],
    ["arrived",   false]
];

if ( _remaining isEqualTo 0 ) then { 0 setFog ([] call FUNC(getFog)) };
