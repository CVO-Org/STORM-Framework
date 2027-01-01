#include "..\script_component.hpp"

/*
* Author: Zorn
* Every machine: one run of the effect loop, once per second while there is a storm.
* Compares the state with the effects that are active on this machine, calls the effect functions and cleans up after the last slot.
* A preset with a signal is as strong as the signal makes it, but never stronger than the storm.
*
* Notes:
* - storm_core_activeSlots holds slot ID -> [effect, effect preset, revision of the last onApply].
* - Effect functions may send a request. Its state is handled in the next run, never in the middle of this one.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call storm_core_fnc_loop
*
* Public: No
*/

// -1 on a client that hasn't got the time of the server yet
if ( CBA_missionTime < 0 ) exitWith {};

private _state = GVAR(state);
private _revision = _state get "revision";
private _remaining = ((_state get "timeEnd") - CBA_missionTime) max 0;

// without the slots that have reached target 0
private _slots = createHashMap;
{
    if ( _remaining > 0 || { (_y select 3) > 0 } ) then { _slots set [_x, _y] };
} forEach (_state get "slots");

// remove what has faded out, is not in the state any more or was replaced by another effect
{
    private _slot = _x;
    _y params ["_effect", "_effectPreset"];

    private _current = _slots getOrDefault [_slot, [""]];
    if ( (_current select 0) isEqualTo _effect ) then { continue };

    GVAR(activeSlots) deleteAt _slot;
    [_effect, "onremove", [_slot, _effectPreset]] call FUNC(callEffect);
} forEach +GVAR(activeSlots);

// apply a new state and update
{
    private _slot = _x;
    _y params ["_effect", "_effectPreset", "", "_to"];

    // not the job of this machine, or there is no player unit yet: the next run tries again
    if !( [_effect] call FUNC(canRunEffect) ) then { continue };

    private _intensity = ([_state, _slot] call FUNC(getIntensity)) min ([["CfgStorm_EffectPresets", _effectPreset] call FUNC(loadClass)] call FUNC(getSignalIntensity));

    private _active = GVAR(activeSlots) getOrDefault [_slot, ["", "", -1]];
    if ( (_active select 2) isNotEqualTo _revision ) then {
        GVAR(activeSlots) set [_slot, [_effect, _effectPreset, _revision]];
        [_effect, "onapply", [_slot, _effectPreset, _intensity, _to, _remaining]] call FUNC(callEffect);
    };

    [_effect, "onupdate", [_slot, _effectPreset, _intensity]] call FUNC(callEffect);
} forEach _slots;

// an effect function may have started a new storm just now
if ( count _slots > 0 || { GVAR(revision) isNotEqualTo _revision } ) exitWith {};

[GVAR(loopHandle)] call CBA_fnc_removePerFrameHandler;
GVAR(loopHandle)  = nil;
GVAR(activeSlots) = nil;
GVAR(state)       = nil;

if ( isServer ) then {
    [QGVAR(update)] call CBA_fnc_removeGlobalEventJIP;
    INFO("The storm has ended");
};
