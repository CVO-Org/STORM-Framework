#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: returns the units that places are picked around: the normal players. A player with Zeus rights doesn't count, and neither
* does a unit that a Zeus remote-controls. Without any normal player both of them count: then a Zeus is alone and tests.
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
private _fnc_isControlled = { !isNull (_this getVariable ["bis_fnc_moduleRemoteControl_owner", objNull]) };

_players = _players select { !(_x isKindOf "HeadlessClient_F") };
private _units = _players select { isNull getAssignedCuratorLogic _x && { !(_x call _fnc_isControlled) } };
if ( _units isEqualTo [] ) then {
    _units = _players + (allUnits select { _x call _fnc_isControlled });
    // a controlled unit can be in both
    _units = _units arrayIntersect _units;
};

_units select {
    alive _x
    && { !isObjectHidden _x }
    // the logics of Zeus and spectator slots
    && { !(_x isKindOf "VirtualMan_F") }
    && { getNumber (configOf _x >> "isPlayableLogic") isNotEqualTo 1 }
    && { !(_x getVariable ["ace_spectator_isSet", false]) }
}
