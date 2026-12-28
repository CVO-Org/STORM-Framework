#include "..\script_component.hpp"

// m/s: no sound below MIN, the full volume of each layer at MAX. Light wind can just be heard, 15 m/s is loud, and from 18 m/s a deeper
// roar joins in
#define WIND_MIN 2
#define WIND_MAX 20
#define WIND_VOLUME 1.8
#define ROAR_MIN 16
#define ROAR_MAX 32
#define ROAR_VOLUME 1.4

/*
* Author: Zorn
* How loud the wind is at a wind speed.
*
* Arguments:
* 0: Wind speed in m/s <NUMBER>
*
* Return Value:
* Volume of the wind and of the roar of a strong storm <ARRAY>
*
* Example:
* [vectorMagnitude wind] call storm_fx_sound_fnc_getWindVolumes
*
* Public: No
*/

params ["_speed"];

[
    WIND_VOLUME * (linearConversion [WIND_MIN, WIND_MAX, _speed, 0, 1, true]) ^ 1.3,
    linearConversion [ROAR_MIN, ROAR_MAX, _speed, 0, ROAR_VOLUME, true]
]
