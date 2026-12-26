#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: handles the requests that came before the mission ran, in their order.
*
* Notes:
* - init.sqf and initServer.sqf run while the mission time is still 0. Too early for a storm: the effects "weather" and "fog" keep the
*   weather of the mission for the end of the storm, and a script may still change it. The Eden modules for effect presets add theirs
*   at the start, too (storm_modules_fnc_modulePreset).
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_core_fnc_handleEarly
*
* Public: No
*/

if ( isNil QGVAR(early) ) exitWith {};

private _early = GVAR(early);
// from now on, the event handlers do it themselves
GVAR(early) = nil;

{
    _x params ["_function", "_arguments"];
    _arguments call _function;
} forEach _early;
