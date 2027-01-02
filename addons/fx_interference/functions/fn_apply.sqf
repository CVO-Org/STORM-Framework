#include "..\script_component.hpp"

// seconds between two checks of the timer
#define TICK 0.25

/*
* Author: Zorn
* onApply of the effect "interference": stores the preset and starts the timer of the failures. The update right after it does the rest.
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
* ["interference", "storm_sfx_interference_Heavy", 0, 1, 600] call storm_sfx_interference_fnc_apply
*
* Public: No
*/

params ["", "_name", "_intensity"];

// a preset in a mission may leave out values: start with a copy of the base class, then overwrite it
private _preset = +(["CfgStorm_EffectPresets", QGVAR(base)] call EFUNC(core,loadClass));
_preset merge [["CfgStorm_EffectPresets", _name] call EFUNC(core,getPreset), true];

GVAR(preset)    = _preset;
GVAR(intensity) = _intensity;

if ( !isNil QGVAR(tickHandle) ) exitWith {};

// a storm never begins with a failure, not even for a late joiner
GVAR(lastFailure) = diag_tickTime;
GVAR(variation)   = 1;
GVAR(tickHandle)  = [FUNC(tick), TICK] call CBA_fnc_addPerFrameHandler;
