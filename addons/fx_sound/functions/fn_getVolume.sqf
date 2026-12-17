#include "..\script_component.hpp"

// how much of the volume is left inside a building or a closed vehicle
#define INSIDE 0.4

/*
* Author: Zorn
* Calculates the volume of a 2D sound from intensity, client setting and shelter.
*
* Arguments:
* 0: Values of the effect preset <HASHMAP>
* 1: Intensity, 0..1 <NUMBER>
* 2: How much the player is shielded from the wind, 0..1 <NUMBER>
*
* Return Value:
* Volume, 0..5 <NUMBER>
*
* Example:
* [_preset, 0.5, 0] call storm_fx_sound_fnc_getVolume
*
* Public: No
*/

params ["_preset", "_intensity", "_inside"];

private _volume = linearConversion [_preset get "intensitystart", 1, _intensity, 0, _preset get "volume", true];

_volume * SET(volume) * (linearConversion [0, 1, _inside, 1, INSIDE, true])
