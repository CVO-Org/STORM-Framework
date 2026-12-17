#include "..\script_component.hpp"

// seconds between two runs of the loop
#define LOOP_INTERVAL 1

/*
* Author: Zorn
* Every machine: takes over a new state and starts the loop, which applies it in the next frame.
* A state that isn't newer than the last one is ignored. A joining machine can get the same state twice, and one that
* arrives late must not bring back a storm that has ended.
*
* Arguments:
* 0: State <HASHMAP>
*
* Return Value:
* None
*
* Example:
* [_state] call storm_core_fnc_handleUpdate
*
* Public: No
*/

params ["_state"];

private _revision = _state get "revision";
if ( _revision <= GVAR(revision) ) exitWith {};

// the only value that stays after the storm
GVAR(revision) = _revision;

// local handlers of the event share the same HashMap
GVAR(state) = +_state;

// before the loop: the effects read their values from here. A preset never changes, so what is already there is the same
if ( "presets" in GVAR(state) ) then {
    if ( isNil QGVAR(addedPresets) ) then { GVAR(addedPresets) = createHashMap };
    GVAR(addedPresets) merge [GVAR(state) get "presets"];
};

if ( isNil QGVAR(activeSlots) ) then { GVAR(activeSlots) = createHashMap };

// a new handler runs in the next frame, the old one would wait for up to a second
if ( !isNil QGVAR(loopHandle) ) then { [GVAR(loopHandle)] call CBA_fnc_removePerFrameHandler };
GVAR(loopHandle) = [FUNC(loop), LOOP_INTERVAL] call CBA_fnc_addPerFrameHandler;
