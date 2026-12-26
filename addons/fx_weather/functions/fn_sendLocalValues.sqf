#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: sends the targets of gusts, waves, lightnings and humidity to every client, also to those that join later.
*
* Arguments:
* 0: Values at the end, other values in it are ignored <HASHMAP>
* 1: End of the transition in CBA_missionTime <NUMBER>
* 2: The storm has ended <BOOL>
*
* Return Value:
* None
*
* Example:
* [storm_fx_weather_baseline, CBA_missionTime, true] call storm_fx_weather_fnc_sendLocalValues
*
* Public: No
*/

params ["_values", "_timeEnd", "_isEnd"];

private _local = createHashMap;
{
    if ( _x in _values ) then { _local set [_x, _values get _x] };
} forEach ["gusts", "waves", "lightnings", "humidity"];

if ( count _local isEqualTo 0 ) exitWith {};

[QGVAR(localValues), [_local, _timeEnd, _isEnd], QGVAR(localValues)] call CBA_fnc_globalEventJIP;
