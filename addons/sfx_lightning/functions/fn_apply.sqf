#include "..\script_component.hpp"

// a fall that starts this close to the target of the last rise counts as after the peak: the storm passes over
#define PEAK_MARGIN 0.05

/*
* Author: Zorn
* onApply of the effect "lightning": stores the values of the slot. The strikes come from storm_sfx_lightning_fnc_update.
*
* Notes:
* - storm_sfx_lightning_slots holds slot ID -> [values of the effect preset, CBA_missionTime of the last update,
*   thunder of the last strike, side, scale, direction for calm weather, target of the last rise].
* - Scale: the intensity at which the strikes are as close as at the highest intensity. A rise sets it to its target, so a
*   storm that only grows to 0.3 comes just as close, also if it grew to more before. A fall keeps it: the strikes move away.
*   A change without a transition can only raise it.
* - Side 1: the strikes are on the side the storm comes from. -1: it has passed over the players and moves on.
*   A storm that grows comes from its side again. One that falls after the target of its last rise has passed, one that
*   falls before moves back on the side it came from. A change to a weaker storm is such a fall. A transition that keeps
*   the intensity makes it the target, so the next fall passes.
* - All slots share the direction for calm weather, so they come from the same side.
*
* Arguments:
* 0: Slot ID <STRING>
* 1: Effect preset <STRING>
* 2: Intensity now <NUMBER>
* 3: Intensity at the end of the transition <NUMBER>
*
* Return Value:
* None
*
* Example:
* ["lightning_storm_sfx_lightning_NonLethal", "storm_sfx_lightning_NonLethal", 0, 1, 600] call storm_sfx_lightning_fnc_apply
*
* Public: No
*/

params ["_slot", "_name", ["_from", 0], ["_to", 0]];

private _values = [_name] call FUNC(getValues);
if ( count _values isEqualTo 0 ) exitWith {};

if ( isNil QGVAR(slots) ) then { GVAR(slots) = createHashMap };

// everything but the values goes on for a slot that is already there. A new one takes the calm direction of the others
private _others = values GVAR(slots);
private _calm = [random 360, (_others select 0) select 5] select (_others isNotEqualTo []);
(GVAR(slots) getOrDefault [_slot, [nil, CBA_missionTime, [], 1, 0, _calm, 0]]) params ["", "_lastUpdate", "_lastThunder", "_side", "_scale", "_calm", "_target"];

switch ( true ) do {
    case ( _to > _from ): { _side = 1; _target = _to; _scale = _to };
    case ( _to < _from ): { if ( _from >= _target - PEAK_MARGIN ) then { _side = -1 } };
    default { _target = _from; _scale = _scale max _to };
};

GVAR(slots) set [_slot, [_values, _lastUpdate, _lastThunder, _side, _scale, _calm, _target]];
