#include "..\script_component.hpp"

/*
* Author: Zorn
* Changes one weather value. Rain and wind only on the server, the others are local to each machine.
*
* Notes:
* - Not for overcast: it needs the whole duration at once, see storm_fx_weather_fnc_weatherApply.
* - Waves and lightnings only have a visible effect with "Manual Override" in the Eden intel settings.
*
* Arguments:
* 0: "rain", "gusts", "waves", "lightnings", "humidity" or "wind" <STRING>
* 1: Value, see storm_fx_weather_fnc_getCurrent <NUMBER, ARRAY>
* 2: Duration in seconds. Not for humidity, which changes at once, and wind, which the engine always moves at its own speed <NUMBER>
*
* Return Value:
* None
*
* Example:
* ["rain", 0.5, 1] call storm_fx_weather_fnc_setValue
*
* Public: No
*/

params ["_key", "_value", "_duration"];

switch ( _key ) do {
    case "rain":       { _duration setRain       _value };
    case "gusts":      { _duration setGusts      _value };
    case "waves":      { _duration setWaves      _value };
    case "lightnings": { _duration setLightnings _value };
    case "humidity":   { setHumidity _value };
    // locked, otherwise the engine changes it again
    case "wind":       { setWind [_value select 0, _value select 1, true] };
};
