#include "..\script_component.hpp"

// a fall that starts this close to the highest intensity counts as after the peak: the storm passes over
#define PEAK_MARGIN 0.05

/*
* Author: Zorn
* onApply of the effect "lightning": stores the values of the slot. The strikes come from storm_sfx_lightning_fnc_update.
*
* Notes:
* - storm_sfx_lightning_slots holds slot ID -> [values of the effect preset, CBA_missionTime of the last update,
*   thunder of the last strike, side, highest intensity, direction for calm weather].
* - Side 1: the strikes are on the side the storm comes from. -1: it has passed over the players and moves on.
*   A storm that grows comes from its side again. One that falls after its highest intensity has passed, one that
*   falls before moves back on the side it came from.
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

// everything but the values goes on for a slot that is already there
(GVAR(slots) getOrDefault [_slot, [nil, CBA_missionTime, [], 1, 0, random 360]]) params ["", "_lastUpdate", "_lastThunder", "_side", "_top", "_calm"];

if ( _to > _from ) then { _side = 1 };
if ( _to < _from && { _from >= _top - PEAK_MARGIN } ) then { _side = -1 };
_top = _top max _to max _from;

GVAR(slots) set [_slot, [_values, _lastUpdate, _lastThunder, _side, _top, _calm]];
