#include "..\script_component.hpp"

/*
* Author: Zorn
* A large meteor that comes down at a position, with some small ones around it. With or without a storm, and everyone sees it.
*
* Notes:
* - All of them come from the same direction, that of the storm if there is one with debris.
* - A hill or a building on the way can stop them earlier.
*
* Arguments:
* 0: Position ASL, only the place on the map counts <ARRAY>
* 1: They kill and destroy vehicles, up to 40 m around the large one <BOOL> (default: false)
*
* Return Value:
* None
*
* Example:
* [getPosASL myCar, true] call storm_sfx_debris_fnc_meteor
*
* Public: Yes
*/

params [ ["_position", [], [[]], [2, 3]], ["_isDangerous", false, [false]] ];

if !( count _position in [2, 3] ) exitWith {};

[QGVAR(meteor), [_position, _isDangerous]] call CBA_fnc_serverEvent;
