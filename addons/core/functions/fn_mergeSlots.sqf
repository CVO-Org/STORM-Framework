#include "..\script_component.hpp"

/*
* Author: Zorn
* Compares the slots of the running storm with those of the new preset, so that presets cross-fade:
* - in both: from the current intensity to the new target, with the new effect preset
* - only new: from 0 to the new target
* - only old: from the current intensity to 0
*
* Notes:
* - The target is intensity * coef, limited to 0..1. The state only holds the result.
* - A new slot with target 0 counts as not in the preset.
* - An old slot that is at 0 is left out.
* - If another effect takes over the slot, it starts at 0.
*
* Arguments:
* 0: Running slots: slot ID -> [effect, effect preset, current intensity] <HASHMAP>
* 1: Slots of the new preset: slot ID -> [effect, effect preset, coef] <HASHMAP>
* 2: Intensity of the new storm, 0..1 <NUMBER>
*
* Return Value:
* Slot ID -> [effect, effect preset, from, to] <HASHMAP>
*
* Example:
* [createHashMap, ["storm_presets_SnowStorm"] call storm_core_fnc_getStormSlots, 0.75] call storm_core_fnc_mergeSlots
*
* Public: No
*/

params ["_running", "_new", "_intensity"];

private _slots = createHashMap;

// everything that runs fades out ...
{
    _y params ["_effect", "_effectPreset", "_current"];
    if ( _current > 0 ) then { _slots set [_x, [_effect, _effectPreset, _current, 0]] };
} forEach _running;

// ... unless the new preset uses the slot
{
    _y params ["_effect", "_effectPreset", "_coef"];

    private _to = (_intensity * _coef) max 0 min 1;
    if ( _to isEqualTo 0 ) then { continue };

    (_slots getOrDefault [_x, []]) params [ ["_oldEffect", ""], "", ["_from", 0] ];
    if ( _oldEffect isNotEqualTo _effect ) then { _from = 0 };

    _slots set [_x, [_effect, _effectPreset, _from, _to]];
} forEach _new;

_slots
