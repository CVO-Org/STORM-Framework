#include "..\script_component.hpp"

/*
* Author: Zorn
* Applies the given weather data, either instantly or over time.
*
* Notes:
* - setLightnings and setWaves have no effect (even though lightnings/waves return the new value)
*   unless "Manual Override" is enabled in the mission's Eden intel settings.
* - setFog with duration > 0 is capped at 1 - windStr (confirmed in-game), instant changes are not.
*   setWind does not change windStr.
*
* Arguments:
* 0: Weather data, as returned by FUNC(getCurrentWeatherData) <HASHMAP>
* 1: Duration of the transition in seconds <NUMBER>
*
* Return Value:
* None
*
* Example:
* [call FUNC(getCurrentWeatherData), 60] call FUNC(applyWeather);
*
* Public: No
*/

params [ "_weatherData", "_duration" ];

{
    switch (_x) do {
        case "overcast":    { _duration setOvercast   _y };
        case "rain":        { _duration setRain       _y };
        case "lightning":   { _duration setLightnings _y };
        case "fog":         { _duration setFog        _y };
        case "wind":        { [_y, _duration] call FUNC(setWindGradual) };
        case "gusts":       { _duration setGusts      _y };
        case "waves":       { _duration setWaves      _y };
        case "temperature": { [_y, _duration] call FUNC(setTemperatureShift) };
    };
} forEach _weatherData;
