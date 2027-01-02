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

_data params ["_values", "_lastUpdate", "", "_side", "_scale", "_calm"];
_data set [1, CBA_missionTime];
if ( _intensity <= 0 ) exitWith {};

// distances, spread and direction of this moment, see storm_sfx_lightning_fnc_apply for scale and side
private _now = [_values, (_intensity / (_scale max 0.01)) min 1] call FUNC(getArea);
private _heading = [_now, _side, _calm] call FUNC(getHeading);

// when the wind dies down, the strikes stay where they last came from
if ( vectorMagnitude wind >= WIND_LEAST ) then { _data set [5, (windDir + 180) mod 360] };

private _chance = (CBA_missionTime - _lastUpdate) / ([_values, _intensity] call FUNC(getInterval));
private _targets = [] call EFUNC(core_placement,getTargets);

{
    if ( random 1 >= _chance ) then { continue };

    // any member, so the strikes aren't always around the same player
    private _position = [_now, selectRandom (_x select 1), _targets, _heading] call FUNC(getPosition);
    if ( _position isNotEqualTo [] ) then {
        // the slot keeps its last thunder, so the next strike plays another one
        _data set [2, [_position, _name, _data param [2, []]] call FUNC(handleStrike)];
    };
} forEach ([_targets, _now get "distancemax"] call EFUNC(core_placement,groupTargets));
