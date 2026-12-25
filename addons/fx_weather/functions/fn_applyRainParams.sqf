#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: sets the rain parameters, they are local to each client.
*
* Arguments:
* 0: 17 values for setRain, [] for the default of the terrain <ARRAY>
*
* Return Value:
* None
*
* Example:
* [[]] call storm_fx_weather_fnc_applyRainParams
*
* Public: No
*/

if ( !hasInterface ) exitWith {};

params ["_rainParams"];

setRain _rainParams;
