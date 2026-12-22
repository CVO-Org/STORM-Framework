#include "..\script_component.hpp"

// seconds between two checks of the timer
#define TICK 0.5

/*
* Author: Zorn
* onApply of the effect "blink": stores the preset of a slot and starts the timer with the first slot.
* Another preset in the same slot goes on with the pause that is already running.
*
* Notes:
* - storm_sfx_blink_slots holds slot ID -> HashMap with the values of the slot. Normally there is only the slot "blink".
*
* Arguments:
* 0: Slot ID <STRING>
* 1: Effect preset <STRING>
* 2: Intensity right now <NUMBER>
*
* Return Value:
* None
*
* Example:
* ["blink", "storm_sfx_blink_Sand", 0, 1, 600] call storm_sfx_blink_fnc_apply
*
* Public: No
*/

params ["_slot", "_name", "_intensity"];

if ( isNil QGVAR(slots) ) then {
    GVAR(slots)      = createHashMap;
    GVAR(lastBlink)  = diag_tickTime;
    GVAR(blurHandle) = [] call FUNC(createBlur);
    GVAR(tickHandle) = [FUNC(tick), TICK] call CBA_fnc_addPerFrameHandler;
};

// a preset in a mission may leave out values: start with a copy of the base class, then overwrite it
private _preset = +(["CfgStorm_EffectPresets", QGVAR(base)] call EFUNC(core,loadClass));
_preset merge [["CfgStorm_EffectPresets", _name] call EFUNC(core,getPreset), true];

// a storm never begins with a blink, not even for a late joiner
private _data = GVAR(slots) getOrDefault [_slot, createHashMapFromArray [
    ["pauseStart", CBA_missionTime],
    ["variation",  1]
], true];

_data set ["preset",    _preset];
_data set ["intensity", _intensity];
