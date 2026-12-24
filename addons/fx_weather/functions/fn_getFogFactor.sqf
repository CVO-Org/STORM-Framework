#include "..\script_component.hpp"

// fogBeta0Max of Altis, Stratis, Malden, Tanoa and VR. All presets are made for it
#define NORMAL 0.05

/*
* Author: Zorn
* Returns how much denser the fog has to be on this terrain to look like on Altis. It comes from the config of the terrain: Livonia
* has a ten times lower fogBeta0Max, so it is 10 there.
*
* Arguments:
* 0: Terrain <STRING> (default: worldName)
*
* Return Value:
* Factor, 1 if the terrain doesn't say how dense its fog is <NUMBER>
*
* Example:
* ["Enoch"] call storm_fx_weather_fnc_getFogFactor
*
* Public: No
*/

params [ ["_world", worldName] ];

private _max = getNumber (configFile >> "CfgWorlds" >> _world >> "fogBeta0Max");
if ( _max <= 0 ) exitWith { 1 };

// numbers from a config aren't exact
private _factor = NORMAL / _max;
[_factor, 1] select (abs (_factor - 1) < 0.01)
