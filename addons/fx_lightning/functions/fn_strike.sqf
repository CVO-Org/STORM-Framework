#include "..\script_component.hpp"

/*
* Author: Zorn
* A single lightning strike at a position, with or without a storm. Everyone sees it. It is harmless unless the preset says otherwise.
*
* Notes:
* - Only damage, damageVehicle, damageRadius and fire of the preset are used. The strike hits exactly the given position.
*
* Arguments:
* 0: Position ASL <ARRAY>
* 1: Effect preset, not case-sensitive <STRING> (default: "storm_sfx_lightning_NonLethal")
*
* Return Value:
* None
*
* Example:
* [getPosASL myTower, "storm_sfx_lightning_Lethal"] call storm_sfx_lightning_fnc_strike
*
* Public: Yes
*/

params [ ["_position", [], [[]], 3], ["_preset", QGVAR(NonLethal), [""]] ];

if ( count _position isNotEqualTo 3 ) exitWith {};

[QGVAR(strike), [_position, _preset]] call CBA_fnc_serverEvent;
