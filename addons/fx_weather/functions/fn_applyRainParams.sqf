#include "..\script_component.hpp"

#define HUMIDITY_SNOW 0.25

/*
* Author: Zorn
* Client: sets the rain parameters, they are local to each client.
* For the snow of a storm it also sets a low humidity, because the engine doesn't change it while it snows. After rain, footsteps
* would sound wet for the whole storm. The old value comes back when the snow of the storm ends.
*
* Arguments:
* 0: 17 values for setRain, [] for the default of the terrain <ARRAY>
* 1: They are the snow of a storm <BOOL>
*
* Return Value:
* None
*
* Example:
* [[], false] call storm_fx_weather_fnc_applyRainParams
*
* Public: No
*/

if ( !hasInterface ) exitWith {};

params ["_rainParams", "_isStormSnow"];

setRain _rainParams;

if ( _isStormSnow ) exitWith {
    if ( isNil QGVAR(humidity) ) then { GVAR(humidity) = humidity };
    setHumidity HUMIDITY_SNOW;
};

if ( !isNil QGVAR(humidity) ) then {
    setHumidity GVAR(humidity);
    GVAR(humidity) = nil;
};
