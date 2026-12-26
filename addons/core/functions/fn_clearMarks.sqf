#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: removes all marks on the ground at once, see storm_core_fnc_placeMark.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_core_fnc_clearMarks
*
* Public: No
*/

{ { deleteVehicle _x } forEach _x } forEach GETMGVAR(marks,[]);
GVAR(marks) = nil;
