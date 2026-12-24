#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: returns the players that objects can come down near to.
*
* Arguments:
* None
*
* Return Value:
* Units <ARRAY>
*
* Example:
* call storm_sfx_debris_fnc_getTargets
*
* Public: No
*/

private _players = [[player], allPlayers] select isMultiplayer;
_players select { [_x] call FUNC(isTarget) }
