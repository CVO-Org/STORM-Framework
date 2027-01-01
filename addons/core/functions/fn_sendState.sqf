#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: builds the state for a validated request and sends it to every machine, also to those that join later.
* The fixed JIP ID makes sure that they only get the latest state.
*
* Arguments:
* 0: Storm, "" to end the storm <STRING>
* 1: Duration in seconds <NUMBER>
* 2: Intensity, 0..1 <NUMBER>
* 3: Slots of the storm, see storm_core_fnc_getStormSlots <HASHMAP>
*
* Return Value:
* None
*
* Example:
* ["", 600, 0, createHashMap] call storm_core_fnc_sendState
*
* Public: No
*/

params ["_storm", "_duration", "_intensity", "_stormSlots"];

private _active = !isNil QGVAR(state);
private _runningSlots = createHashMap;

// fade from what is there right now, also in the middle of a transition
if ( _active ) then {
    {
        _y params ["_effect", "_effectPreset"];
        _runningSlots set [_x, [_effect, _effectPreset, [GVAR(state), _x] call FUNC(getIntensity)]];
    } forEach (GVAR(state) get "slots");
};

private _slots = [_runningSlots, _stormSlots, _intensity] call FUNC(mergeSlots);

// with a storm, an empty list still has to be sent: the other machines have effects to remove
if ( !_active && { count _slots isEqualTo 0 } ) exitWith {
    INFO_1("Nothing to do: there is no storm and the request doesn't start one ('%1')",_storm);
};

private _state = createHashMapFromArray [
    ["revision",  GVAR(revision) + 1],
    ["storm",     _storm],
    ["timeStart", CBA_missionTime],
    ["timeEnd",   CBA_missionTime + _duration],
    ["slots",     _slots]
];

// other machines can't read added presets from config, and neither those with the changed entries of a storm. Also those that only fade out, a late joiner needs them too
if ( !isNil QGVAR(addedPresets) ) then {
    private _presets = createHashMap;
    {
        private _key = toLowerANSI (_y select 1);
        if ( _key in GVAR(addedPresets) ) then { _presets set [_key, GVAR(addedPresets) get _key] };
    } forEach _slots;
    if ( count _presets > 0 ) then { _state set ["presets", _presets] };
};

INFO_4("New state %1: storm '%2' - intensity %3 in %4 s",GVAR(revision) + 1,_storm,_intensity,_duration);

[QGVAR(update), [_state], QGVAR(update)] call CBA_fnc_globalEventJIP;
