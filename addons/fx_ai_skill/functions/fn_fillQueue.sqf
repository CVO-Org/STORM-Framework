#include "..\script_component.hpp"

// seconds between the start of two rounds
#define ROUND_INTERVAL 1
// Restoring ends when no unit in the whole game has the variable any more, also none of another machine.
// Not before the minimum: the storm of another machine can end a moment later
#define RESTORE_MIN 5
#define RESTORE_MAX 60

/*
* Author: Zorn
* Starts a new round: collects the units this machine has to handle.
* - During a storm: all living AI that is local. This also finds new units and those that have changed the owner.
* - After a storm: all local units that still have the variable. Ends the handler when there is none left on any machine,
*   so a unit that changes the owner in this moment is restored as well.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call storm_fx_ai_skill_fnc_fillQueue
*
* Public: No
*/

GVAR(nextRound) = CBA_missionTime + ROUND_INTERVAL;

// a unit that comes back later must not be compared with an old record
{
    private _unit = _y select 0;
    if ( isNull _unit || { !local _unit } ) then { GVAR(records) deleteAt _x };
} forEach +GVAR(records);

private _fnc_isChanged = { !isNil { _this getVariable QGVAR(original) } };

if ( !isNil QGVAR(factors) ) exitWith {
    GVAR(queue) = entities [["CAManBase"], [], true, true] select {
        local _x && { !isPlayer _x || { _x call _fnc_isChanged } }
    };
};

// the dead as well, they are not handled during a storm
private _changed = entities [["CAManBase"], [], true, false] select { _x call _fnc_isChanged };
GVAR(queue) = _changed select { local _x };

private _time = CBA_missionTime - GVAR(restoreStart);
private _done = _changed isEqualTo [] && { _time >= RESTORE_MIN };
if ( !_done && { _time < RESTORE_MAX } ) exitWith {};

if ( !_done ) then { WARNING_1("%1 units have not got their original AI skills back",count _changed) };

[GVAR(handle)] call CBA_fnc_removePerFrameHandler;
GVAR(handle)       = nil;
GVAR(queue)        = nil;
GVAR(nextRound)    = nil;
GVAR(records)      = nil;
GVAR(restoreStart) = nil;
