#include "..\script_component.hpp"

/*
* Author: Zorn
* Calculates how strong an effect is right now, for a machine that doesn't show it yet.
* The strength moves in a straight line between the strengths of both ends. The current intensity alone isn't enough for
* that, because of the minimum: on the way from 0 to 0.2 the strength goes from 0 to 0.5.
*
* Arguments:
* 0: Slot ID <STRING>
* 1: Effect preset <HASHMAP>
* 2: Intensity right now, used without a storm <NUMBER>
*
* Return Value:
* Strength, 0..1 <NUMBER>
*
* Example:
* ["post_colorcorrections_0", _preset, 0.1] call storm_core_post_fnc_getStartStrength
*
* Public: No
*/

params ["_slot", "_preset", "_intensity"];

private _state = missionNamespace getVariable [QEGVAR(core,state), createHashMap];
private _values = (_state getOrDefault ["slots", createHashMap]) getOrDefault [_slot, []];
if ( _values isEqualTo [] ) exitWith { _intensity };

_values params ["", "", "_from", "_to"];

linearConversion [
    _state get "timeStart",
    _state get "timeEnd",
    CBA_missionTime,
    [_preset, _from] call FUNC(getStrength),
    [_preset, _to] call FUNC(getStrength),
    true
]
