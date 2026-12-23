#include "..\script_component.hpp"

/*
* Author: Zorn
* A single object that comes down at a position, with or without a storm. Everyone sees it. It is harmless unless the preset says
* otherwise.
*
* Notes:
* - Something on the way can stop it earlier, for example a roof or a tree. distanceMin of the preset doesn't count here.
*
* Arguments:
* 0: Position ASL <ARRAY>
* 1: Effect preset, not case-sensitive <STRING> (default: "storm_sfx_debris_Rocks")
*
* Return Value:
* None
*
* Example:
* [getPosASL myCar, "storm_sfx_debris_Rocks_Dangerous"] call storm_sfx_debris_fnc_drop
*
* Public: Yes
*/

params [ ["_position", [], [[]], 3], ["_preset", QGVAR(Rocks), [""]] ];

if ( count _position isNotEqualTo 3 ) exitWith {};

[QGVAR(drop), [_position, _preset]] call CBA_fnc_serverEvent;
