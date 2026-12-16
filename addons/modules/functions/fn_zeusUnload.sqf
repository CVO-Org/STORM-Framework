#include "..\script_component.hpp"

/*
* Author: Zorn
* onUnload of the Zeus dialog, after OK and Cancel: deletes the module that the Zeus has placed.
*
* Arguments:
* 0: Display <DISPLAY>
*
* Return Value:
* None
*
* Example:
* _this call storm_modules_fnc_zeusUnload
*
* Public: No
*/

params ["_display"];

private _logic = _display getVariable [QGVAR(logic), objNull];

// a Zeus can also open the dialog on a module from Eden, which may still wait for its trigger. Only those have attributes
if ( !isNil { _logic getVariable "Action" } ) exitWith {};

deleteVehicle _logic;
