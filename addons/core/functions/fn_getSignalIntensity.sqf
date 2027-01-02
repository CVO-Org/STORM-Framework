#include "..\script_component.hpp"

/*
* Author: Zorn
* How strong the signal of an effect preset makes it right now: 0 at its signalMin, 1 at its signalMax.
*
* Arguments:
* 0: Values of the effect preset <HASHMAP>
* 1: Value of the signal <NUMBER> (default: the current one)
*
* Return Value:
* Intensity, 0..1. 1 for a preset without a signal: nothing holds it back <NUMBER>
*
* Example:
* [["CfgStorm_EffectPresets", "storm_fx_leafabscission_Wind"] call storm_core_fnc_getPreset, 10] call storm_core_fnc_getSignalIntensity
*
* Public: Yes
*/

params [ ["_values", createHashMap, [createHashMap]], "_value" ];

private _signal = _values getOrDefault ["signal", ""];
if ( _signal isEqualTo "" ) exitWith { 1 };

if ( isNil "_value" ) then { _value = [_signal] call FUNC(getSignal) };

// a preset of a mission may leave them out
private _min = _values getOrDefault ["signalmin", 0];
private _max = _values getOrDefault ["signalmax", _min];

// linearConversion can't divide by a range of 0
if ( _max <= _min ) exitWith { parseNumber (_value > _min) };

linearConversion [_min, _max, _value, 0, 1, true]
