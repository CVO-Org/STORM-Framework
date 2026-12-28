#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: the object breaks up, all of its parts go on from there at once.
*
* Arguments:
* 0: [flight from storm_sfx_debris_fnc_traceFlight, values of its effect preset] for each part <ARRAY>
*
* Return Value:
* None
*
* Example:
* [[[_flight, _values]]] call storm_sfx_debris_fnc_launchBreakUp
*
* Public: No
*/

params ["_parts"];

{
    _x params ["_flight", "_values"];
    _flight set ["insky", true];
    [_flight, _values, ""] call FUNC(launch);
} forEach _parts;
