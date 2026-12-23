#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns where an object is at a time of its flight. The same on every machine.
*
* Arguments:
* 0: Flight <HASHMAP>
* 1: Seconds since the start <NUMBER>
*
* Return Value:
* Position ASL <ARRAY>
*
* Example:
* [_flight, 1.5] call storm_sfx_debris_fnc_getPoint
*
* Public: No
*/

params ["_flight", "_time"];

(_flight get "start")
    vectorAdd ((_flight get "velocity") vectorMultiply _time)
    vectorAdd [0, 0, -(_flight get "gravity") * _time * _time / 2]
