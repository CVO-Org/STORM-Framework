#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: starts a transition of gusts, waves, lightnings and humidity. The engine doesn't synchronise them, each machine has its own values.
* The server itself sets them in storm_fx_weather_fnc_weatherUpdate.
*
* Arguments:
* 0: Values at the end, only those that the storm changes <HASHMAP>
* 1: End of the transition in CBA_missionTime <NUMBER>
* 2: The storm has ended, so the values aren't held any more <BOOL>
*
* Return Value:
* None
*
* Example:
* [createHashMapFromArray [["waves", 0.5]], CBA_missionTime + 60, false] call storm_fx_weather_fnc_applyLocalValues
*
* Public: No
*/

if ( isServer || { !hasInterface } ) exitWith {};

// a joining client doesn't have the time of the server yet
[{ CBA_missionTime >= 0 }, {
    params ["_target", "_timeEnd", "_isEnd"];

    // during a storm from the values that were set last
    private _start = [] call FUNC(getCurrent);
    if ( !isNil QGVAR(localTransition) ) then { _start merge [[CBA_missionTime] call FUNC(getLocalValues), true] };

    GVAR(localTransition) = createHashMapFromArray [
        ["start",     _start],
        ["target",    _target],
        ["timeStart", CBA_missionTime],
        ["timeEnd",   _timeEnd],
        ["isEnd",     _isEnd]
    ];

    if ( isNil QGVAR(localHandle) ) then { GVAR(localHandle) = [FUNC(localLoop), 1] call CBA_fnc_addPerFrameHandler };
}, _this] call CBA_fnc_waitUntilAndExecute;
