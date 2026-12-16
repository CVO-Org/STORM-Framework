#include "..\script_component.hpp"

// more units don't cost more per frame, a round only takes longer
#define UNITS_PER_FRAME 10

/*
* Author: Zorn
* Runs every frame during a storm and while units are being restored: handles the next few units of the round.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call storm_fx_ai_skill_fnc_processQueue
*
* Public: No
*/

if ( GVAR(queue) isEqualTo [] ) exitWith {
    if ( CBA_missionTime >= GVAR(nextRound) ) then { call FUNC(fillQueue) };
};

private _units = GVAR(queue) select [0, UNITS_PER_FRAME];
GVAR(queue) deleteRange [0, UNITS_PER_FRAME];

{
    // deleted or handed to another machine since the round has started
    if ( isNull _x || { !local _x } ) then { continue };

    // a player can have taken over a unit of the AI
    if ( isNil QGVAR(factors) || { isPlayer _x } ) then {
        [_x] call FUNC(restoreUnit);
    } else {
        [_x] call FUNC(updateUnit);
    };
} forEach _units;
