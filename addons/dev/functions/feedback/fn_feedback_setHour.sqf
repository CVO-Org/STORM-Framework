#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Sets the time of day that was chosen in the storm list, on the full hour.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call storm_dev_fnc_feedback_setHour;
*
* Public: No
*/

private _date = date;
_date set [3, GET_HOUR];
_date set [4, 0];
setDate _date;
