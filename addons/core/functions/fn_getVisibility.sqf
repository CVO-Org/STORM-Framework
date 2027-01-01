#include "..\script_component.hpp"
#include "..\script_fog.hpp"

/*
* Author: Zorn
* How far one can see in the fog right now, in metres. The formula was measured in pictures, see "Fog" in docs/WEATHER-ENGINE.md.
* The view distance of the video settings doesn't count.
*
* Notes:
* - The other way round is storm_fx_fog_fnc_getFogParams.
* - The same fog is ten times thinner on some terrains, like Livonia. Their fogBeta0Max tells.
*
* Arguments:
* 0: Altitude above sea level in metres <NUMBER>
* 1: Fog, [value, decay, base] <ARRAY> (default: the current fogParams)
* 2: Terrain, class in CfgWorlds <STRING> (default: worldName)
*
* Return Value:
* Metres, at most 20000 <NUMBER>
*
* Example:
* [getPosASL player select 2] call storm_core_fnc_getVisibility
*
* Public: Yes
*/

params [ ["_altitude", 0, [0]], ["_fog", fogParams, [[]], 3], ["_world", worldName, [""]] ];
_fog params ["_value", "_decay", "_base"];

private _config = configFile >> "CfgWorlds" >> _world >> "fogBeta0Max";
private _max = [FOG_BETA_DEFAULT, getNumber _config] select isNumber _config;

// 50: far more than any fog, and small enough for a number
private _density = _max * (exp (4 * _value) - 1) / FOG_RANGE * exp ((_decay * (_base - _altitude)) min 50);
if ( _density * FOG_CLEAR <= FOG_DEPTH(_max) ) exitWith { FOG_CLEAR };

FOG_DEPTH(_max) / _density
