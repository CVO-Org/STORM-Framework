#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: starts the loop that picks the trees, if it doesn't run yet. It stops by itself once neither a storm,
* the background setting nor a module wants leaves.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_sfx_leaves_fnc_startLoop
*
* Public: No
*/

if ( !isServer || { !isNil QGVAR(loopHandle) } ) exitWith {};

// nothing to do: don't start a loop only to stop it again
if ( isNil QGVAR(slots) && { isNil QGVAR(fixed) } && { GETMGVAR(set_background,"") isEqualTo "" } ) exitWith {};

GVAR(loopHandle) = [FUNC(serverTick), SERVER_TICK] call CBA_fnc_addPerFrameHandler;
[] call FUNC(serverTick);
