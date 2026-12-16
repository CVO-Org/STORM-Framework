#include "..\script_component.hpp"

/*
* Author: Zorn
* onApply of the effect "ai_skill": sets where the skill factors start and where they go.
* A running storm goes on from the current factors, so another preset doesn't make the skills jump.
*
* Notes:
* - storm_fx_ai_skill_factors holds the factors of this moment. It is nil while the units are being restored after a storm.
* - A storm that starts while units are still being restored takes over: these units keep the original skills stored on them.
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
* ["ai_skill", "storm_fx_ai_skill_reducedVisibility", 0, 1, 600] call storm_fx_ai_skill_fnc_apply
*
* Public: No
*/

params ["", "_name", "_from", "_to", "_remaining"];

private _preset = ["CfgStorm_EffectPresets", _name] call EFUNC(core,getPreset);

private _start = [];
if ( isNil QGVAR(transition) ) then {
    _start = [_preset, _from] call FUNC(getFactors);
} else {
    // the factors are up to a second old
    call FUNC(update);
    _start = GVAR(factors);
};

GVAR(transition) = [_start, [_preset, _to] call FUNC(getFactors), CBA_missionTime, CBA_missionTime + _remaining];
call FUNC(update);

// start with all units right away
GVAR(queue) = [];
GVAR(nextRound) = 0;

if ( !isNil QGVAR(handle) ) exitWith {};
GVAR(records) = createHashMap;
GVAR(handle) = [FUNC(processQueue)] call CBA_fnc_addPerFrameHandler;
