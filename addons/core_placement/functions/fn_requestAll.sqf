#include "..\script_component.hpp"

// seconds without an answer until it asks again
#define TIMEOUT 10

/*
* Author: Zorn
* Client: asks the server for the whole lists of all types. Not again while it waits for the answer.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_core_placement_fnc_requestAll
*
* Public: No
*/

if ( GETMGVAR(isWaiting,false) ) exitWith {};
GVAR(isWaiting) = true;

[QGVAR(request), [clientOwner]] call CBA_fnc_serverEvent;

[{
    if !( GVAR(isWaiting) ) exitWith {};
    GVAR(isWaiting) = false;
    [] call FUNC(requestAll);
}, [], TIMEOUT] call CBA_fnc_waitAndExecute;
