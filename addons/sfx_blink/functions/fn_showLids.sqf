#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: shows the lids, or takes them away if they are open.
*
* Notes:
* - storm_sfx_blink_lids holds [closure, darkness, closure at the start, seconds until they are there].
* - storm_sfx_blink_lidsHandle is the post process effect. It only exists while the lids can be seen.
*
* Arguments:
* 0: How far the lids are closed, 0 to 1 <NUMBER>
* 1: How dark they are, 1 is black <NUMBER>
* 2: Seconds until they are there. The game moves them in between, every frame <NUMBER> (default: 0)
*
* Return Value:
* None
*
* Example:
* [0.2, 0.9] call storm_sfx_blink_fnc_showLids
*
* Public: No
*/

// next to and after the colours of fx_post, or those would change the black of the lids
#define PRIORITY 1640

params ["_closure", "_darkness", ["_time", 0]];

if ( _closure <= 0 || { _darkness <= 0 } ) exitWith { [] call FUNC(clearLids) };

if ( isNil QGVAR(lidsHandle) ) then {
    GVAR(lidsHandle) = ["ColorCorrections", PRIORITY] call FUNC(createEffect);
    GVAR(lidsGuard)  = [FUNC(guardLids), TICK] call CBA_fnc_addPerFrameHandler;
    // begins open
    GVAR(lidsHandle) ppEffectAdjust ([0, _darkness] call FUNC(getLids));
    GVAR(lidsHandle) ppEffectCommit 0;
    GVAR(lidsHandle) ppEffectEnable true;
};

GVAR(lids)      = [_closure, _darkness, [] call FUNC(getLidsNow), _time];
GVAR(lidsShown) = diag_tickTime;
GVAR(lidsHandle) ppEffectAdjust ([_closure, _darkness] call FUNC(getLids));
GVAR(lidsHandle) ppEffectCommit _time;
