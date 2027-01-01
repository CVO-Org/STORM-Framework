#include "..\script_component.hpp"

// seconds that a client still sets the value from before the storm after its end
#define END_TIME 5

/*
* Author: Zorn
* Server and clients: sets the engine's gusts once per second while there is a storm. A single command for the whole transition isn't
* enough on a client: sometimes a value stops on the way, or doesn't change at all.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [storm_fx_wind_fnc_engineGustsLoop, 1] call CBA_fnc_addPerFrameHandler
*
* Public: No
*/

private _timeEnd = GVAR(engineGusts) get "timeEnd";

// up to the next run
private _step = (_timeEnd - CBA_missionTime) max 0 min 1;
_step setGusts ([CBA_missionTime + _step] call FUNC(getEngineGusts));

if ( !(GVAR(engineGusts) get "isEnd") || { CBA_missionTime < _timeEnd + ([END_TIME, 0] select isServer) } ) exitWith {};

[GVAR(engineGustsHandle)] call CBA_fnc_removePerFrameHandler;
GVAR(engineGustsHandle) = nil;
GVAR(engineGusts) = nil;
