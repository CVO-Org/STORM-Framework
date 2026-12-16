/*
* Author: Zorn
* What this machine knows about the storm right now.
*
* Arguments:
* None
*
* Return Value:
* 0: CBA_missionTime <NUMBER>
* 1: Revision of the newest state <NUMBER>
* 2: Storm preset, "none" without a storm <STRING>
* 3: Active slots, sorted <ARRAY>
* 4: Calls of onApply and onRemove, see mptest_fnc_fakeEffects <ARRAY>
* 5: Last updates: [slot ID, intensity, CBA_missionTime] <ARRAY>
* 6: What is left of a storm: names of variables, "loop", "JIP event" <ARRAY>
*
* Example:
* call mptest_fnc_stormSnapshot;
*
* Public: No
*/

private _active = keys (missionNamespace getVariable ["storm_core_activeSlots", createHashMap]);
_active sort true;

private _preset = "none";
if ( !isNil "storm_core_state" ) then { _preset = storm_core_state get "preset" };

private _updates = [];
{ _updates pushBack [_x, _y select 0, _y select 1] } forEach mptest_stormUpdates;

private _left = ["storm_core_state", "storm_core_activeSlots", "storm_core_loopHandle"] select { !isNil { missionNamespace getVariable _x } };
if ( cba_common_perFrameHandlerArray findIf { (_x select 0) isEqualTo storm_core_fnc_loop } isNotEqualTo -1 ) then { _left pushBack "loop" };
if ( !isNil { cba_events_eventNamespaceJIP getVariable "storm_core_update" } ) then { _left pushBack "JIP event" };

[CBA_missionTime, storm_core_revision, _preset, _active, +mptest_stormCalls, _updates, _left]
