#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: sends new rain parameters to every machine, also to those that join later.
*
* Arguments:
* 0: 17 values for setRain, or "" for the parameters from before the storm <ARRAY, STRING>
*
* Return Value:
* None
*
* Example:
* [""] call storm_fx_weather_fnc_switchRainParams
*
* Public: No
*/

params ["_rainParams"];

GVAR(transition) set ["activeParams", _rainParams];

private _isBaseline = _rainParams isEqualTo "";

// without an answer from a client, [] goes back to the default of the terrain
private _values = if ( _isBaseline ) then { GVAR(baseline) getOrDefault ["rainParams", []] } else { _rainParams };
private _isStormSnow = !_isBaseline && { _values select 15 };

[QGVAR(rainParams), [_values, _isStormSnow], QGVAR(rainParams)] call CBA_fnc_globalEventJIP;
