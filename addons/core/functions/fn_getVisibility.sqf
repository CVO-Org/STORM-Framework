#include "..\script_component.hpp"

// fogBeta0Max of a terrain that has none
#define BETA_DEFAULT 0.05
// Sight = DEPTH / density. From pictures of black and grey plates (WEATHER-ENGINE.md, "Terrain and altitude"): at this distance 10 % of
// their contrast is left
#define DEPTH 0.8
#define VISIBILITY_MAX 20000

/*
* Author: Zorn
* How far one can see in the fog right now, in metres. The formula was measured in pictures, see "Fog" in extras/design/WEATHER-ENGINE.md.
* The view distance of the video settings doesn't count.
*
* Notes:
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
private _max = [BETA_DEFAULT, getNumber _config] select isNumber _config;

// 50: far more than any fog, and small enough for a number
private _density = _max * (exp (4 * _value) - 1) / (exp 4 - 1) * exp ((_decay * (_base - _altitude)) min 50);
if ( _density * VISIBILITY_MAX <= DEPTH ) exitWith { VISIBILITY_MAX };

DEPTH / _density
