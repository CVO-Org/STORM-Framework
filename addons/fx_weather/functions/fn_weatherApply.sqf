#include "..\script_component.hpp"

// average seconds between two of the storm's own gusts, if the preset doesn't set "gustPause"
#define GUST_PAUSE 12

/*
* Author: Zorn
* Server: onApply of the effect "weather". Starts a transition from the weather right now to the values of the preset.
*
* Notes:
* - storm_fx_weather_transition holds the running transition: start and target per value, the times, and the rain parameters.
* - During a storm it continues from the value that was set last, not from what the engine returns: wind never matches exactly,
*   and rain is 0 without enough clouds.
* - Overcast changes in the engine. In singleplayer and for clients that takes up to an hour, see WEATHER-ENGINE.md.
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
* ["weather", "storm_fx_weather_SnowStorm", 0, 0.8, 600] call storm_fx_weather_fnc_weatherApply
*
* Public: No
*/

params ["", "_name", "", "_to", "_remaining"];

private _preset = ["CfgStorm_EffectPresets", _name] call EFUNC(core,getPreset);
private _baseline = [] call FUNC(takeBaseline);
private _running = !isNil QGVAR(transition);

// for the warnings on other machines
if ( !_running ) then { missionNamespace setVariable [QGVAR(baselineOvercast), _baseline get "overcast", true] };

// "" is the baseline
private _activeParams = if ( _running ) then { GVAR(transition) get "activeParams" } else { "" };
private _rainParams = if ( _to > 0 ) then { [_preset] call FUNC(getRainParams) } else { "" };

// what the storm has changed has to go back, also if the new preset doesn't use it
private _always = if ( _running ) then { keys (GVAR(transition) get "target") } else { [] };
if ( _rainParams isNotEqualTo "" ) then { _always pushBackUnique "rain" };

private _target = [_preset, _to, _baseline, _always, [] call FUNC(getNaturalTemperature)] call FUNC(getTargets);

// from sand or snow to rain: held at the value from before the storm, the ground would stay dry in the rain
private _hasNumber = { (_preset getOrDefault [_this, ""]) isEqualType 0 };
if ( _to > 0 && { "rain" call _hasNumber } && { (_preset get "rain") > 0 } && { !("humidity" call _hasNumber) } ) then { _target deleteAt "humidity" };

// With the setting "advanced", a storm that sets the wind makes its own gusts in storm_fx_weather_fnc_windLoop. The engine's are
// off on every machine at once, because a gust of the engine stays for minutes, also after the storm. The baseline brings them
// back at the end. With "normal", "gusts" is the value of the engine
private _advanced = SET(gusts) isEqualTo "advanced" && { "wind" in _target };
private _gusts = _preset getOrDefault ["gusts", ""];
private _ownGusts = 0;
if ( _advanced && { _gusts isEqualType 0 } && { (_preset getOrDefault ["wind", ""]) isEqualType 0 } ) then { _ownGusts = _gusts * _to };
private _gustPause = _preset getOrDefault ["gustpause", ""];
if !( _gustPause isEqualType 0 ) then { _gustPause = GUST_PAUSE };
if ( _advanced ) then { _target set ["gusts", 0] };

private _start = [] call FUNC(getCurrent);
if ( _running ) then {
    { if !( _x in ["overcast", "temperature"] ) then { _start set [_x, [_x] call FUNC(getValue)] } } forEach keys (GVAR(transition) get "target");
};
if ( _advanced ) then { _start set ["gusts", 0] };
private _gustStart = if ( _running ) then { [] call FUNC(getGusts) } else { 0 };

GVAR(transition) = createHashMapFromArray [
    ["start",        _start],
    ["target",       _target],
    ["timeStart",    CBA_missionTime],
    ["timeEnd",      CBA_missionTime + _remaining],
    ["rainParams",   _rainParams],
    ["activeParams", _activeParams],
    ["switchRain",   _rainParams isNotEqualTo _activeParams],
    ["gustStart",    _gustStart],
    ["gustTarget",   _ownGusts],
    ["gustPause",    _gustPause],
    // for storm_fx_weather_fnc_updateTemperature
    ["preset",           _preset],
    ["intensity",        _to],
    ["temperatureCheck", CBA_missionTime + 60]
];

[_target, CBA_missionTime + _remaining, false] call FUNC(sendLocalValues);

if ( "overcast" in _target ) then { _remaining setOvercast (_target get "overcast") };
if ( "temperature" in _target ) then { [_target get "temperature", _remaining] call FUNC(setTemperature) };

if ( "wind" in _target ) then {
    // only read by the server. It stays paused until the end of the storm, otherwise ACE replaces the wind every second
    if ( isNil QGVAR(aceWindDisabled) ) then {
        GVAR(aceWindDisabled) = missionNamespace getVariable ["ace_weather_disableWindSimulation", false];
        ace_weather_disableWindSimulation = true;
    };

    // every frame, because steps of a second are visible in the vegetation. It runs until the end of the storm, for the gusts
    if ( isNil QGVAR(windHandle) ) then { GVAR(windHandle) = [FUNC(windLoop)] call CBA_fnc_addPerFrameHandler };
};
