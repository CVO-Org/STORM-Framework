#include "..\script_component.hpp"

// m/s. Below, "with the wind" has no direction to follow
#define WIND_LEAST 1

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

_data params ["_values", "_lastUpdate", "", "_side", "_top", "_calm"];
_data set [1, CBA_missionTime];
if ( _intensity <= 0 ) exitWith {};

// distances and spread of this moment, see storm_sfx_lightning_fnc_apply for the side
private _now = [_values, (_intensity / (_top max 0.01)) min 1] call FUNC(getArea);
private _heading = switch ( _now get "directionmode" ) do {
    // windDir is where the wind blows to. Without wind the storm keeps a direction of its own
    case 1: { [_calm, windDir + 180] select (vectorMagnitude wind >= WIND_LEAST) };
    case 2: { _now get "direction" };
    default { -1 };
};
if ( _heading >= 0 && { _side < 0 } ) then { _heading = (_heading + 180) mod 360 };

private _chance = (CBA_missionTime - _lastUpdate) / ([_values, _intensity] call FUNC(getInterval));
private _targets = call FUNC(getTargets);

{
    if ( random 1 >= _chance ) then { continue };

    private _position = [_now, _x, _targets, _heading] call FUNC(getPosition);
    if ( _position isNotEqualTo [] ) then {
        // the slot keeps its last thunder, so the next strike plays another one
        _data set [2, [_position, _name, _data param [2, []]] call FUNC(handleStrike)];
    };
} forEach ([_targets, _now get "distancemax"] call FUNC(groupTargets));
