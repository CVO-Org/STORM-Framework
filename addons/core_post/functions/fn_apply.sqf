#include "..\script_component.hpp"

/*
* Author: Zorn
* onApply of the effect "post": blends the post-processing effect of a slot to its new target, over the remaining duration.
* A slot keeps its handle, also with another effect preset. The game blends from what is on the screen right now.
*
* Arguments:
* 0: Slot ID <STRING>
* 1: Effect preset <STRING>
* 2: Intensity right now <NUMBER>
* 3: Target intensity <NUMBER>
* 4: Remaining duration in seconds <NUMBER>
*
* Return Value:
* None
*
* Example:
* ["post_colorcorrections_0", "storm_presets_CC_Alias", 0, 1, 600] call storm_core_post_fnc_apply
*
* Public: No
*/

params ["_slot", "_name", "_from", "_to", "_remaining"];

private _preset = ["CfgStorm_EffectPresets", _name] call EFUNC(core,getPreset);

// without an effect rather than with the look of the old preset, which nothing would change any more
if !( [_preset] call FUNC(isComplete) ) exitWith {
    ERROR_1("Effect preset '%1' skipped: it is incomplete. It has to be derived from a class like storm_core_post_CC_base",_name);
    [_slot] call FUNC(remove);
};

private _type = _preset get "type";

// a handle can't change its type
private _current = GETMGVAR(handles,createHashMap) getOrDefault [_slot, []];
if ( _current isNotEqualTo [] && { (_current select 0) isNotEqualTo _type } ) then {
    [_slot] call FUNC(remove);
    _current = [];
};

private _handle = _current param [1, -1];

if ( _handle < 0 ) then {
    _handle = [_type, _preset get "priority"] call FUNC(createHandle);
    if ( _handle < 0 ) exitWith {};

    if ( isNil QGVAR(handles) ) then { GVAR(handles) = createHashMap };
    GVAR(handles) set [_slot, [_type, _handle]];

    // the look of this moment at once, for a late joiner that is in the middle of a storm
    if ( _remaining > 0 ) then {
        _handle ppEffectAdjust ([_preset, [_slot, _preset, _from] call FUNC(getStartStrength)] call FUNC(getValues));
        _handle ppEffectCommit 0;
    };
    _handle ppEffectEnable true;
};

if ( _handle < 0 ) exitWith {
    ERROR_2("Effect preset '%1': the game can't create a post-processing effect of the type '%2'",_name,_type);
};

_handle ppEffectAdjust ([_preset, [_preset, _to] call FUNC(getStrength)] call FUNC(getValues));
_handle ppEffectCommit _remaining;
