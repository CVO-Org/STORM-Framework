#include "..\script_component.hpp"

/*
* Author: Zorn
* Server and clients: starts a transition of the engine's gusts. The engine doesn't synchronise them, each machine has its own value.
*
* Arguments:
* 0: Gusts at the end, 0..1 <NUMBER>
* 1: End of the transition in CBA_missionTime. Right now or earlier: at once <NUMBER>
* 2: The storm has ended, so the value isn't held any more <BOOL>
*
* Return Value:
* None
*
* Example:
* [0, CBA_missionTime, false] call storm_fx_wind_fnc_applyEngineGusts
*
* Public: No
*/

if ( !isServer && { !hasInterface } ) exitWith {};

// a joining client doesn't have the time of the server yet
if ( CBA_missionTime < 0 ) exitWith { [{ CBA_missionTime >= 0 }, FUNC(applyEngineGusts), _this] call CBA_fnc_waitUntilAndExecute };

params ["_target", "_timeEnd", "_isEnd"];

GVAR(engineGusts) = createHashMapFromArray [
    // during a storm from the value that was set last
    ["start",     if ( isNil QGVAR(engineGusts) ) then { gusts } else { [CBA_missionTime] call FUNC(getEngineGusts) }],
    ["target",    _target],
    ["timeStart", CBA_missionTime],
    ["timeEnd",   _timeEnd],
    ["isEnd",     _isEnd]
];

if ( isNil QGVAR(engineGustsHandle) ) then { GVAR(engineGustsHandle) = [FUNC(engineGustsLoop), 1] call CBA_fnc_addPerFrameHandler };
[] call FUNC(engineGustsLoop);
