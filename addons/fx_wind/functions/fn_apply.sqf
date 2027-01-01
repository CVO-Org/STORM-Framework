#include "..\script_component.hpp"

// seconds after a storm in which a new one still uses the wind from before the first. The engine needs some seconds to get back to it
#define KEEP_TIME 60
// average seconds between two of the storm's own gusts, if the preset doesn't set "gustPause"
#define GUST_PAUSE 12

/*
* Author: Zorn
* Server: onApply of the effect "wind". Starts a transition from the wind right now to the values of the preset.
*
* Notes:
* - storm_fx_wind_transition holds the running transition: the wind and the storm's own gusts at start and end, and the times.
*   "setsWind": the storm changes the wind. "engineGusts": target of the engine's gusts, missing if the storm doesn't change them.
* - During a storm it continues from the value that was set last, not from what the engine returns: that never matches exactly.
* - storm_fx_wind_baseline is the wind and the engine's gusts from before the storm. It stays the same for the whole storm.
* - With the setting "advanced", a storm that sets the wind makes its own gusts in storm_fx_wind_fnc_windLoop. The engine's are off on
*   every machine at once, because a gust of the engine stays for minutes, also after the storm. storm_fx_wind_fnc_remove brings them
*   back. With "normal", "gusts" is the value of the engine.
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
* ["wind", "storm_fx_wind_Default", 0, 0.8, 600] call storm_fx_wind_fnc_apply
*
* Public: No
*/

params ["", "_name", "", "_to", "_remaining"];

private _preset = ["CfgStorm_EffectPresets", _name] call EFUNC(core,getPreset);
private _running = !isNil QGVAR(transition);

if ( !_running && { isNil QGVAR(baseline) || { CBA_missionTime > GVAR(lastEnd) + KEEP_TIME } } ) then {
    GVAR(baseline) = createHashMapFromArray [["wind", wind], ["gusts", gusts]];
};

private _speed = _preset getOrDefault ["speed", ""];
private _gusts = _preset getOrDefault ["gusts", ""];
private _gustPause = _preset getOrDefault ["gustpause", ""];
if !( _gustPause isEqualType 0 ) then { _gustPause = GUST_PAUSE };

// what the storm has changed has to go back, also if the new preset doesn't use it
private _hasSpeed = _speed isEqualType 0;
private _hasSetWind = _running && { GVAR(transition) get "setsWind" };
private _setsWind = _hasSpeed || _hasSetWind;
private _advanced = _setsWind && { SET(gusts) isEqualTo "advanced" };

private _transition = createHashMapFromArray [
    ["start",      if ( _hasSetWind ) then { [] call FUNC(getWind) } else { wind }],
    ["target",     [_speed, _to, GVAR(baseline) get "wind"] call FUNC(getTarget)],
    ["timeStart",  CBA_missionTime],
    ["timeEnd",    CBA_missionTime + _remaining],
    ["setsWind",   _setsWind],
    ["gustStart",  if ( _running ) then { [] call FUNC(getGusts) } else { 0 }],
    ["gustTarget", if ( _advanced && { _hasSpeed } && { _gusts isEqualType 0 } ) then { _gusts * _to } else { 0 }],
    ["gustPause",  _gustPause]
];

private _baseGusts = GVAR(baseline) get "gusts";
if ( _running && { "engineGusts" in GVAR(transition) } ) then { _transition set ["engineGusts", _baseGusts] };
if ( _gusts isEqualType 0 ) then { _transition set ["engineGusts", _baseGusts + (_gusts - _baseGusts) * _to] };
if ( _advanced ) then { _transition set ["engineGusts", 0] };

GVAR(transition) = _transition;

if ( "engineGusts" in _transition ) then {
    private _timeEnd = CBA_missionTime + ([_remaining, 0] select _advanced);
    [QGVAR(engineGusts), [_transition get "engineGusts", _timeEnd, false], QGVAR(engineGusts)] call CBA_fnc_globalEventJIP;
};

if ( !_setsWind ) exitWith {};

// only read by the server. It stays paused until the end of the storm, otherwise ACE replaces the wind every second
if ( isNil QGVAR(aceWindDisabled) ) then {
    GVAR(aceWindDisabled) = missionNamespace getVariable ["ace_weather_disableWindSimulation", false];
    ace_weather_disableWindSimulation = true;
};

// every frame, because steps of a second are visible in the vegetation. It runs until the end of the storm, for the gusts
if ( isNil QGVAR(windHandle) ) then { GVAR(windHandle) = [FUNC(windLoop)] call CBA_fnc_addPerFrameHandler };
