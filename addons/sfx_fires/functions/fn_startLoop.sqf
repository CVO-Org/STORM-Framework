#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: starts the loop that lights and puts out the fires. Nothing happens if it runs already.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_sfx_fires_fnc_startLoop
*
* Public: No
*/

if ( !isServer || { !isNil QGVAR(loopHandle) } || { isNil QGVAR(slots) } ) exitWith {};

GVAR(loopHandle) = [FUNC(serverTick), SERVER_TICK] call CBA_fnc_addPerFrameHandler;
[] call FUNC(serverTick);
