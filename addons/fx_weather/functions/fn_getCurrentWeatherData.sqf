#include "..\script_component.hpp"

/*
* Author: Zorn
* Function to return the current Weather Data
*
* Arguments:
*
* Return Value:
* None
*
* Example:
* ['something', player] call prefix_component_fn_getCurrentWeatherData
*
* Public: No
*/

private _data = createHashMapFromArray [
    [ "overcast",  overcast               ],
    [ "rain",      rain                   ],
    [ "lightning", lightnings             ],
    [ "fog",       fogParams              ],
    [ "wind",      [wind#0, wind#1, true] ],
    [ "gusts",     gusts                  ],
    [ "waves",     waves                  ]
];

if (! isNil "ace_weather_temperatureShift") then { _data set ["temperature", ace_weather_temperatureShift]; };

_data
