#include "..\script_component.hpp"

// seconds that the values from before the storm are still set after its end
#define END_TIME 5

/*
* Author: Zorn
* Client: sets gusts, waves, lightnings and humidity once per second while there is a storm. A single command for the whole transition isn't
* enough on a client: sometimes a value stops on the way, or doesn't change at all.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [storm_fx_weather_fnc_localLoop, 1] call CBA_fnc_addPerFrameHandler
*
* Public: No
*/

private _timeEnd = GVAR(localTransition) get "timeEnd";

// up to the next run
private _step = (_timeEnd - CBA_missionTime) max 0 min 1;
{ [_x, _y, _step] call FUNC(setValue) } forEach ([CBA_missionTime + _step] call FUNC(getLocalValues));

if ( !(GVAR(localTransition) get "isEnd") || { CBA_missionTime < _timeEnd + END_TIME } ) exitWith {};

[GVAR(localHandle)] call CBA_fnc_removePerFrameHandler;
GVAR(localHandle)     = nil;
GVAR(localTransition) = nil;
