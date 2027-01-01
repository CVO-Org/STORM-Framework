#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: returns the units that places are picked around: the normal players. A player with Zeus rights doesn't count, and neither
* does a unit that a Zeus remote-controls. Without any normal player the Zeus players count: then a Zeus is alone and tests.
*
* Notes:
* - Who is connected decides whether there is a normal player. One who is dead or a spectator is still there, so the Zeus doesn't
*   take over until the respawn.
* - Never counted: the dead, hidden units, headless clients, spectators, and logics without a body.
*
* Arguments:
* 0: Units of the players <ARRAY> (default: all players)
*
* Return Value:
* Units <ARRAY>
*
* Example:
* [] call storm_core_placement_fnc_getTargets
*
* Public: No
*/

params [ ["_players", [[player], allPlayers] select isMultiplayer] ];

// the module of the game marks a controlled unit with its Zeus, for everyone
_players = _players select {
    !(_x isKindOf "HeadlessClient_F")
    && { isNull (_x getVariable ["bis_fnc_moduleRemoteControl_owner", objNull]) }
};

private _normal = _players select { isNull getAssignedCuratorLogic _x };
if ( _normal isEqualTo [] ) then { _normal = _players };

_normal select {
    alive _x
    && { !isObjectHidden _x }
    // the logics of Zeus and spectator slots
    && { !(_x isKindOf "VirtualMan_F") }
    && { getNumber (configOf _x >> "isPlayableLogic") isNotEqualTo 1 }
    && { !(_x getVariable ["ace_spectator_isSet", false]) }
}
