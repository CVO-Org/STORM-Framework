#include "..\script_component.hpp"

/*
* Author: Zorn
* Function freeze current weather transitions
*
* Arguments:
*
* Return Value:
* None
*
* Example:
* ['something', player] call prefix_component_fn_freezeWeather
*
* Public: No
*/


private _weatherData = call FUNC(getCurrentWeatherData);
[ _weatherData, 0 ] call FUNC(applyWeather);

forceWeatherChange;
