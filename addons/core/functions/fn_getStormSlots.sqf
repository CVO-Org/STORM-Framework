#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns the slots of a storm preset. Everything that can't be used is skipped with a log line, the rest still works:
* - effects that are not loaded
* - effect presets that are unknown, a base class or belong to another effect
* - effect presets for a slot that is already taken, the first one is used
*
* Notes:
* - An empty result doesn't mean that the storm preset is valid. Check it with storm_core_fnc_getPreset first.
*
* Arguments:
* 0: Storm preset, not case-sensitive <STRING>
*
* Return Value:
* Slot ID -> [effect, effect preset, coef]. Empty if the storm preset was rejected or nothing in it can be used <HASHMAP>
*
* Example:
* ["storm_presets_SnowStorm"] call storm_core_fnc_getStormSlots
*
* Public: No
*/

params [ ["_storm", "", [""]] ];

private _slots = createHashMap;
private _preset = ["CfgStorm_Presets", _storm] call FUNC(getPreset);
if ( count _preset isEqualTo 0 ) exitWith { _slots };

// HashMaps have no fixed order - sorted, so a slot that is used twice always goes to the same preset
private _groups = keys _preset select { (_preset get _x) isEqualType createHashMap };
_groups sort true;

{
    private _group = _x;
    private _values = _preset get _group;
    private _effectPresets = [_values get "presets"] param [0, [], [[]]];
    private _coef = [_values get "coef"] param [0, 1, [0]];

    if ( _effectPresets isEqualTo [] ) then { continue };

    if ( count (["CfgStorm_Effects", _group] call FUNC(loadClass)) isEqualTo 0 ) then {
        WARNING_2("Storm preset '%1': effect '%2' is not loaded - skipped",_storm,_group);
        continue
    };

    {
        // logs the reason itself
        private _resolved = [_x] call FUNC(resolveEffectPreset);
        if ( _resolved isEqualTo [] ) then { continue };

        _resolved params ["_effect", "_slot", "_effectPreset"];

        if ( _effect != _group ) then {
            WARNING_4("Storm preset '%1': effect preset '%2' belongs to effect '%3' and not to '%4' - skipped",_storm,_effectPreset,_effect,_group);
            continue
        };

        if ( _slot in _slots ) then {
            WARNING_4("Storm preset '%1': slot '%2' is already used by '%3' - '%4' skipped",_storm,_slot,(_slots get _slot) select 1,_effectPreset);
            continue
        };

        _slots set [_slot, [_effect, _effectPreset, _coef]];
    } forEach _effectPresets;
} forEach _groups;

_slots
