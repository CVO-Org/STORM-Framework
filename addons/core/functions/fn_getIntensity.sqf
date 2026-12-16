#include "..\script_component.hpp"

/*
* Author: Zorn
* Calculates the intensity of a slot from the state. It is never stored or sent.
*
* Arguments:
* 0: State <HASHMAP>
* 1: Slot ID <STRING>
* 2: Time <NUMBER> (default: CBA_missionTime)
*
* Return Value:
* Intensity, 0..1. 0 if the state doesn't have the slot <NUMBER>
*
* Example:
* [storm_core_state, "fog"] call storm_core_fnc_getIntensity
*
* Public: No
*/

params [ "_state", "_slot", ["_time", CBA_missionTime] ];

private _values = (_state get "slots") getOrDefault [_slot, []];
if ( _values isEqualTo [] ) exitWith { 0 };

_values params ["", "", "_from", "_to"];
private _timeEnd = _state get "timeEnd";

// also covers a duration of 0, which linearConversion can't divide by
if ( _time >= _timeEnd ) exitWith { _to };

linearConversion [_state get "timeStart", _timeEnd, _time, _from, _to, true]
