#include "..\script_component.hpp"

// Metres where the way from no fog to a storm starts to count evenly. With more, a storm at half intensity has hardly any fog; with less,
// weak storms are too thick
#define FAR 500
// the same as no fog, see storm_core_fnc_getVisibility
#define CLEAR 20000

/*
* Author: Zorn
* The sight between two others. It gets shorter by the same share in every moment: from 500 to 20 m, it is 100 m halfway.
*
* Notes:
* - With an even change of the density, nothing would happen at first, and then the fog would be there within a moment.
* - Both ends are exact, also without any fog.
*
* Arguments:
* 0: From, metres <NUMBER>
* 1: To, metres <NUMBER>
* 2: Part, 0..1 <NUMBER>
*
* Return Value:
* Metres, 20000 without fog <NUMBER>
*
* Example:
* [20000, 13, 0.5] call storm_fx_weather_fnc_mixVisibility
*
* Public: No
*/

params ["_from", "_to", "_part"];

if ( _part <= 0 ) exitWith { _from };
if ( _part >= 1 ) exitWith { _to };

([_from, _to] apply { [1 / _x, 0] select (_x >= CLEAR) }) params ["_start", "_end"];
private _startFog = _start max (1 / FAR);
private _endFog = _end max (1 / FAR);

private _density = exp ((1 - _part) * ln _startFog + _part * ln _endFog)
    + (_start - _startFog) * (1 - _part)
    + (_end - _endFog) * _part;

if ( _density <= 1 / CLEAR ) exitWith { CLEAR };
1 / _density
