#include "..\script_component.hpp"

// seconds
#define QUIET_TIME 3600
// seconds that the baseline is kept for a storm that starts right after this one, see storm_fx_fog_fnc_apply
#define KEEP_TIME 5

/*
* Author: Zorn
* Server: onRemove of the effect "fog". The fog from before the storm comes back. After a normal transition it is already there,
* after a stop with duration 0 it isn't.
*
* Notes:
* - When a setFog ends, the engine picks a new forecast for fog and for overcast. So a very long one follows, otherwise the clouds
*   would never get back to the baseline. They need up to an hour.
*
* Arguments:
* 0: Slot ID <STRING>
* 1: Effect preset <STRING>
*
* Return Value:
* None
*
* Example:
* ["fog", "storm_fx_fog_Default"] call storm_fx_fog_fnc_remove
*
* Public: No
*/

if ( isNil QGVAR(transition) ) exitWith {};

0 setFog GVAR(baseline);
QUIET_TIME setFog GVAR(baseline);

GVAR(transition) = nil;

// another storm may start and end before that, then its own end counts
GVAR(ends) = (missionNamespace getVariable [QGVAR(ends), 0]) + 1;
[{
    if ( !isNil QGVAR(transition) || { GVAR(ends) isNotEqualTo (_this select 0) } ) exitWith {};
    GVAR(baseline) = nil;
    GVAR(ends) = nil;
}, [GVAR(ends)], KEEP_TIME] call CBA_fnc_waitAndExecute;
