#include "..\script_component.hpp"

// fog at the camera from which the flash starts to disappear in it, and from which on nothing is left of it by day
#define FOG_START 0.2
#define FOG_FULL 0.5

// metres
#define DISTANCE_FULL 200
#define DISTANCE_NONE 3000

/*
* Author: Zorn
* Calculates how much a strike lights up the fog around the player. Without fog it is 0: the light and the bolt are visible then.
*
* Arguments:
* 0: Metres from the camera to the strike <NUMBER>
* 1: Altitude of the camera above sea level <NUMBER>
* 2: Value, decay and base of the fog, see fogParams <ARRAY>
*
* Return Value:
* 0..1 <NUMBER>
*
* Example:
* [500, 20, fogParams] call storm_sfx_lightning_fnc_getFogFlash
*
* Public: No
*/

params ["_distance", "_altitude", "_fog"];
_fog params ["_value", "_decay", "_base"];

private _density = (_value * exp (((_base - _altitude) * _decay) min 10)) min 1;

linearConversion [FOG_START, FOG_FULL, _density, 0, 1, true] * linearConversion [DISTANCE_FULL, DISTANCE_NONE, _distance, 1, 0, true]
