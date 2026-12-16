#include "..\script_component.hpp"

// rain and snow need at least this
#define OVERCAST_RAIN 0.5

/*
* Author: Zorn
* getWarnings of the effect "weather": tells if rain or snow isn't possible or will be late. The rule is explained in DESIGN.md.
*
* Arguments:
* 0: Effect preset <STRING>
* 1: Target intensity, 0..1 <NUMBER>
* 2: Duration in seconds <NUMBER>
* 3: Overcast before the transition. In multiplayer that of a client <NUMBER>
*
* Return Value:
* Texts, empty if everything is fine <ARRAY>
*
* Example:
* ["storm_fx_weather_SnowStorm", 0.8, 600, overcast] call storm_fx_weather_fnc_weatherGetWarnings
*
* Public: No
*/

params ["_name", "_intensity", "_duration", "_start"];

private _preset = ["CfgStorm_EffectPresets", _name] call EFUNC(core,getPreset);

private _rain = _preset getOrDefault ["rain", ""];
if ( !(_rain isEqualType 0) || { _rain <= 0 } ) exitWith { [] };

// during a storm, the target doesn't start at the overcast of now
private _target = missionNamespace getVariable [QGVAR(baselineOvercast), _start];
private _overcast = _preset getOrDefault ["overcast", ""];
if ( _overcast isEqualType 0 ) then { _target = _target + (_overcast - _target) * _intensity };

if ( _target < OVERCAST_RAIN ) exitWith { [format [LLSTRING(warning_noRain), (round (_target * 100)) min 49]] };
if ( _start >= OVERCAST_RAIN ) exitWith { [] };

// minutes until overcast is high enough
_duration = _duration / 60;
private _part = (OVERCAST_RAIN - _start) / (_target - _start);
private _wait = if ( isMultiplayer ) then {
    60 * _part + (1 - _part) * _duration / 2
} else {
    (60 max (_duration + 30)) * _part
};

private _late = round (_wait - _duration);
if ( _late <= 0 ) exitWith { [] };

[format [LLSTRING(warning_late), _late]]
