#include "..\script_component.hpp"

/*
* Author: Zorn
* A space station or a rocket burns up in the atmosphere: it crosses the sky, breaks up, and its parts come down around a position. With or
* without a storm, and everyone sees it.
*
* Notes:
* - One of the large parts comes down at the position, the others in a strip of a few hundred metres along the way.
* - It takes about 20 seconds until the first impact.
*
* Arguments:
* 0: Position ASL, only the place on the map counts <ARRAY>
* 1: The parts kill, destroy vehicles, and the large ones buildings too <BOOL> (default: false)
*
* Return Value:
* None
*
* Example:
* [getPosASL myCar, true] call storm_sfx_debris_fnc_spaceDebris
*
* Public: Yes
*/

params [ ["_position", [], [[]], [2, 3]], ["_isDangerous", false, [false]] ];

if !( count _position in [2, 3] ) exitWith {};

[QGVAR(spaceDebris), [_position, _isDangerous]] call CBA_fnc_serverEvent;
