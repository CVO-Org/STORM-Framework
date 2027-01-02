#include "..\script_component.hpp"

// Steps in which the value changes, so it is sent rarely
#define STEP 0.05

/*
* Author: Zorn
* Server: returns how much all flocks call right now, as a factor for the calls per minute of their mood: nothing at night,
* more in the half hour after sunrise, less in rain.
*
* Notes:
* - The server works it out and sends it, so every machine has exactly the same number and with it the same calls.
*
* Arguments:
* 0: Time of day in hours <NUMBER> (default: now)
* 1: Sun or moon, 0 night, 1 day <NUMBER> (default: now)
* 2: Rain from 0 to 1 <NUMBER> (default: now)
*
* Return Value:
* Factor, 0 silent, 1 as the mood says <NUMBER>
*
* Example:
* [] call storm_fx_avifauna_fnc_getRate
*
* Public: No
*/

params [ ["_dayTime", dayTime], ["_sun", sunOrMoon], ["_rain", rain] ];

private _config = [] call FUNC(getConfig);

private _rate = _sun;

(date call BIS_fnc_sunriseSunsetTime) params ["_sunrise"];
if ( _sunrise > 0 && { _dayTime >= _sunrise } && { _dayTime < _sunrise + (_config get "dawntime") } ) then {
    _rate = _rate * (_config get "dawnrate");
};

_rate = _rate * linearConversion [0, 1, _rain, 1, _config get "rainrate", true];

// a storm that builds up makes them quiet before they go
_rate = _rate * ([] call FUNC(getStorm));

STEP * round (_rate / STEP)
