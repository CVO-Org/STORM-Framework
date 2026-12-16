#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: sends the targets of gusts, waves and lightnings to every client, also to those that join later.
*
* Arguments:
* 0: Values at the end, other values in it are ignored <HASHMAP>
* 1: End of the transition in CBA_missionTime <NUMBER>
*
* Return Value:
* None
*
* Example:
* [storm_fx_weather_baseline, CBA_missionTime] call storm_fx_weather_fnc_sendLocalValues
*
* Public: No
*/

params ["_values", "_timeEnd"];

private _local = createHashMap;
{
    if ( _x in _values ) then { _local set [_x, _values get _x] };
} forEach ["gusts", "waves", "lightnings"];

if ( count _local isEqualTo 0 ) exitWith {};

[QGVAR(localValues), [_local, _timeEnd], QGVAR(localValues)] call CBA_fnc_globalEventJIP;
