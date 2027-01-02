#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns where an object is at a time of its flight. The same on every machine.
*
* Notes:
* - With "drag" the air slows the object down: the speed gets closer to that of a free fall in air, which is gravity / drag straight
*   down. So a fast and flat flight gets slower and steeper.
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

private _drag = _flight getOrDefault ["drag", 0];
if ( _drag > 0 ) exitWith {
    private _fall = [0, 0, -(_flight get "gravity") / _drag];
    (_flight get "start")
        vectorAdd (((_flight get "velocity") vectorDiff _fall) vectorMultiply ((1 - exp (-_drag * _time)) / _drag))
        vectorAdd (_fall vectorMultiply _time)
};

(_flight get "start")
    vectorAdd ((_flight get "velocity") vectorMultiply _time)
    vectorAdd [0, 0, -(_flight get "gravity") * _time * _time / 2]
