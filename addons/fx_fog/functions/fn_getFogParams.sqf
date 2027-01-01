#include "..\script_component.hpp"

// The lowest decay except 0 that clients in multiplayer can get, see WEATHER-ENGINE.md
#define DECAY_MIN 0.0078

/*
* Author: Zorn
* The fog in which one can see a given distance: the other way round of storm_core_fnc_getVisibility.
*
* Notes:
* - First the value goes up. It can't be higher than 1, so for a shorter sight the base is above the altitude. That needs a decay: a fog
*   that is the same everywhere gets the lowest one then, so it is thinner far above.
* - With value 1, one sees about 16 m on most terrains, and 200 m on those with a thin fog like Livonia.
*
* Arguments:
* 0: How far one can see in metres. From 20000 on there is no fog <NUMBER>
* 1: Decay, like in fogParams <NUMBER> (default: 0)
* 2: Altitude above sea level in metres where one can see that far <NUMBER> (default: 0)
* 3: Terrain, class in CfgWorlds <STRING> (default: worldName)
*
* Return Value:
* [value, decay, base] for setFog <ARRAY>
*
* Example:
* 60 setFog ([5, 0.0157, getPosASL player select 2] call storm_fx_fog_fnc_getFogParams)
*
* Public: Yes
*/

params [ ["_visibility", 20000, [0]], ["_decay", 0, [0]], ["_altitude", 0, [0]], ["_world", worldName, [""]] ];

if ( _visibility >= FOG_CLEAR ) exitWith { [0, _decay, _altitude] };

private _config = configFile >> "CfgWorlds" >> _world >> "fogBeta0Max";
private _max = [FOG_BETA_DEFAULT, getNumber _config] select isNumber _config;

private _range = FOG_DEPTH(_max) / (_visibility max 0.1) / _max * FOG_RANGE;
private _value = ln (1 + _range) / 4;
if ( _value <= 1 ) exitWith { [_value, _decay, _altitude] };
if ( _decay < 0 ) exitWith { [1, _decay, _altitude] };

// what value 1 can't do
_decay = _decay max DECAY_MIN;
[1, _decay, _altitude + ln (_range / FOG_RANGE) / _decay]
