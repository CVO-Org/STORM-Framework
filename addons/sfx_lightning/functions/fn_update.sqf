#include "..\script_component.hpp"

/*
* Author: Zorn
* onUpdate of the effect "lightning", once per second on the server: decides for every group of players if there is a strike now.
* The chance is the time since the last run divided by the interval. So the strikes come at random times, the interval is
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
* ["lightning_storm_sfx_lightning_NonLethal", "storm_sfx_lightning_NonLethal", 0.5] call storm_sfx_lightning_fnc_update
*
* Public: No
*/

params ["_slot", "_name", "_intensity"];

// the slot doesn't exist if the preset was rejected
private _data = GETMGVAR(slots,createHashMap) getOrDefault [_slot, []];
if ( _data isEqualTo [] ) exitWith {};

_data params ["_values", "_lastUpdate"];
_data set [1, CBA_missionTime];
if ( _intensity <= 0 ) exitWith {};

private _chance = (CBA_missionTime - _lastUpdate) / ([_values, _intensity] call FUNC(getInterval));
private _targets = call FUNC(getTargets);

{
    if ( random 1 >= _chance ) then { continue };

    private _position = [_values, _x, _targets] call FUNC(getPosition);
    if ( _position isNotEqualTo [] ) then { [_position, _name] call FUNC(handleStrike) };
} forEach ([_targets, _values get "distancemax"] call FUNC(groupTargets));
