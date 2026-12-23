#include "..\script_component.hpp"

/*
* Author: Zorn
* Ends the failure of the devices: no noise, no crackling, and the panels are as before.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_sfx_interference_fnc_endFailure
*
* Public: No
*/

if ( isNil QGVAR(failure) ) exitWith {};

private _handle = GVAR(failure) getOrDefault ["handle", -1];
if ( _handle >= 0 ) then {
    [_handle] call CBA_fnc_removePerFrameHandler;
    QGVAR(layer) cutText ["", "PLAIN"];
};

private _sound = GVAR(failure) get "sound";
if ( _sound >= 0 ) then { stopSound _sound };

[GVAR(failure) get "panels"] call FUNC(openPanels);

GVAR(failure) = nil;
GVAR(lastFailure) = diag_tickTime;
