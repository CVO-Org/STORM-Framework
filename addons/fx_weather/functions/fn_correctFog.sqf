#include "..\script_component.hpp"

// How much denser the fog gets with its value, measured in pictures. See "Fog" in extras/design/WEATHER-ENGINE.md
#define DENSITY(value) (exp (4 * (value)) - 1)

// The lowest decay except 0 that clients in multiplayer can get is 1/127 = 0.00787. A bit less, so they get it no matter if the game
// rounds up or to the nearest step
#define DECAY_MIN 0.0078

/*
* Author: Zorn
* Returns a fog that is denser by a factor. On terrains with a thin fog, the same values hide much less, and this makes up for it.
*
* Notes:
* - The density at an altitude is DENSITY(value) * exp (decay * (base - altitude)), times the fogBeta0Max of the terrain.
* - First the value goes up. It can't be higher than 1, so the rest comes from a base altitude further above the players. That needs a
*   decay: a fog that is the same everywhere gets the lowest one, so it is thinner far above the players.
* - A fog with a lower decay than that is written with its base at the altitude of argument 2. It is the same fog, but the base
*   doesn't jump when the value reaches 1 during a transition.
* - A negative decay (fog above the base) only gets the higher value.
*
* Arguments:
* 0: Fog, [density, decay, base altitude] like in fogParams <ARRAY>
* 1: Factor, below 1 for a thinner fog <NUMBER>
* 2: Altitude in m above sea level where the density has to be right. Without it, the value can get higher than 1 <NUMBER> (optional)
*
* Return Value:
* [density, decay, base altitude] <ARRAY>
*
* Example:
* [[0.7, 0, 0], 10, 100] call storm_fx_weather_fnc_correctFog
*
* Public: No
*/

params ["_fog", "_factor", "_altitude"];
_fog params ["_value", "_decay", "_base"];

if ( _factor isEqualTo 1 || { _value <= 0 } ) exitWith { +_fog };

private _density = _factor * DENSITY(_value);
if ( !isNil "_altitude" && { _decay >= 0 && { _decay < DECAY_MIN } } ) then {
    _density = _density * exp (_decay * (_base - _altitude));
    _base = _altitude;
};
_value = ln (1 + _density) / 4;
if ( isNil "_altitude" || { _value <= 1 } ) exitWith { [_value, _decay, _base] };
if ( _decay < 0 ) exitWith { [1, _decay, _base] };

// what value 1 can't do
private _missing = ln (_density / DENSITY(1));
private _decayNew = _decay max DECAY_MIN;

[1, _decayNew, _altitude + (_missing + _decay * (_base - _altitude)) / _decayNew]
