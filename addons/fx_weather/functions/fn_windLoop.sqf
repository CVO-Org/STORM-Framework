#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: sets the wind every frame until the transition has ended. After that, storm_fx_weather_fnc_weatherUpdate keeps it.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [storm_fx_weather_fnc_windLoop] call CBA_fnc_addPerFrameHandler
*
* Public: No
*/

["wind", ["wind"] call FUNC(getValue), 0] call FUNC(setValue);

if ( CBA_missionTime < (GVAR(transition) get "timeEnd") ) exitWith {};

[GVAR(windHandle)] call CBA_fnc_removePerFrameHandler;
GVAR(windHandle) = nil;
