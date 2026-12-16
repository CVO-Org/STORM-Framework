#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: changes gusts, waves and lightnings. The server doesn't synchronise them, each machine has its own values.
* The server itself sets them in storm_fx_weather_fnc_weatherUpdate.
*
* Arguments:
* 0: Values at the end, only those that the storm changes <HASHMAP>
* 1: End of the transition in CBA_missionTime <NUMBER>
*
* Return Value:
* None
*
* Example:
* [createHashMapFromArray [["waves", 0.5]], CBA_missionTime + 60] call storm_fx_weather_fnc_applyLocalValues
*
* Public: No
*/

if ( isServer || { !hasInterface } ) exitWith {};

// a joining client doesn't have the time of the server yet
[{ CBA_missionTime >= 0 }, {
    params ["_values", "_timeEnd"];
    private _remaining = (_timeEnd - CBA_missionTime) max 0;
    { [_x, _y, _remaining] call FUNC(setValue) } forEach _values;
}, _this] call CBA_fnc_waitUntilAndExecute;
