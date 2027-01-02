#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: starts what a machine with a player does for the birds, once. The server asks for it when the birds are turned on for the
* first time, and a machine that joins later gets the same message.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_fx_avifauna_fnc_startClient
*
* Public: No
*/

if ( !hasInterface || { GETMGVAR(isStarted,false) } ) exitWith {};
GVAR(isStarted) = true;

// the calls, from the next slot on
[{ [] call FUNC(slot) }, [], SLOT - (CBA_missionTime mod SLOT)] call CBA_fnc_waitAndExecute;

// the birds of the flocks that fly already, and of those that come into view
[{ [] call FUNC(showTick) }, SHOW_TICK] call CBA_fnc_addPerFrameHandler;
