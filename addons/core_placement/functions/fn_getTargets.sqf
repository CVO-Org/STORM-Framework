#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: returns the units that places are picked around: every player's unit, and every unit a Zeus remote-controls.
* A Zeus who is only a camera counts as nobody, a Zeus with a visible unit counts like everyone else.
*
* Arguments:
* None
*
* Return Value:
* Units <ARRAY>
*
* Example:
* [] call storm_core_placement_fnc_getTargets
*
* Public: No
*/

private _units = [[player], allPlayers] select isMultiplayer;

// the module of the game marks the controlled unit with its Zeus, for everyone
_units append (allUnits select { !isNull (_x getVariable ["bis_fnc_moduleRemoteControl_owner", objNull]) });

(_units arrayIntersect _units) select {
    alive _x
    && { !isObjectHidden _x }
    // headless clients, and the logics of Zeus and spectator slots
    && { !(_x isKindOf "VirtualMan_F") }
    && { getNumber (configOf _x >> "isPlayableLogic") isNotEqualTo 1 }
    && { !(_x getVariable ["ace_spectator_isSet", false]) }
}
