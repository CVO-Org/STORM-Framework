#include "..\script_component.hpp"

/*
* Author: Zorn
* Rounds a decay of the fog to what clients in multiplayer can get: multiples of 1/127, and a bit less, so they get it no matter if the
* game rounds up or to the nearest step. See "Fog in multiplayer" in extras/design/WEATHER-ENGINE.md.
*
* Arguments:
* 0: Decay <NUMBER>
*
* Return Value:
* Decay <NUMBER>
*
* Example:
* [ln 2 / 44] call storm_fx_weather_fnc_getDecay
*
* Public: No
*/

params ["_decay"];

private _steps = round (abs _decay * 127);
private _rounded = floor (_steps / 127 * 10000) / 10000;
[_rounded, -_rounded] select (_decay < 0)
