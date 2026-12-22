#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: returns the players that strikes can be near to.
*
* Arguments:
* None
*
* Return Value:
* Units <ARRAY>
*
* Example:
* call storm_sfx_lightning_fnc_getTargets
*
* Public: No
*/

private _players = [[player], allPlayers] select isMultiplayer;
_players select { [_x] call FUNC(isTarget) }
