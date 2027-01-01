#include "..\script_component.hpp"

/*
* Author: Zorn
* onUpdate of the effect "debris", once per second on the server: decides for every group of players if there is a shower now.
* The chance is the time since the last run divided by the interval. So the showers come at random times, the interval is
* their average, and there are no timers that have to follow the intensity or be stopped.
*
* Arguments:
* 0: Slot ID <STRING>
* 1: Effect preset <STRING>
* 2: Current intensity <NUMBER>
*
* Return Value:
* None
*
* Example:
* ["debris_storm_sfx_debris_Rocks", "storm_sfx_debris_Rocks", 0.5] call storm_sfx_debris_fnc_update
*
* Public: No
*/

params ["_slot", "", "_intensity"];

// the slot doesn't exist if the preset was rejected
private _data = GETMGVAR(slots,createHashMap) getOrDefault [_slot, []];
if ( _data isEqualTo [] ) exitWith {};

_data params ["_values", "_lastUpdate"];
_data set [1, CBA_missionTime];

_intensity = linearConversion [_values get "intensitystart", 1, _intensity, 0, 1, true];
if ( _intensity <= 0 ) exitWith {};

private _chance = (CBA_missionTime - _lastUpdate) / ([_values, _intensity] call FUNC(getInterval));
private _number = round linearConversion [0, 1, _intensity, 1, (_values get "number") max 1, true];
private _targets = [] call EFUNC(core_placement,getTargets);

{
    if ( random 1 >= _chance ) then { continue };

    // any member, so the showers aren't always around the same player
    private _center = selectRandom (_x select 1);
    for "_i" from 1 to _number do {
        private _flight = [_values, _center, _targets] call FUNC(findFlight);
        if ( count _flight > 0 ) then { [_flight, _values, _slot] call FUNC(launch) };
    };
} forEach ([_targets, _values get "distancemax"] call EFUNC(core_placement,groupTargets));
