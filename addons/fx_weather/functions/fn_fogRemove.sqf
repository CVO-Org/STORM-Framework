#include "..\script_component.hpp"

// seconds
#define QUIET_TIME 3600
// seconds that the baseline is kept for a storm that starts right after this one, see storm_fx_weather_fnc_fogApply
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
* ["fog", "storm_fx_weather_fog_Dynamic_40"] call storm_fx_weather_fnc_fogRemove
*
* Public: No
*/

if ( isNil QGVAR(fog) ) exitWith {};

0 setFog GVAR(fogBaseline);
QUIET_TIME setFog GVAR(fogBaseline);

GVAR(fog) = nil;

// another storm may start and end before that, then its own end counts
GVAR(fogEnds) = (missionNamespace getVariable [QGVAR(fogEnds), 0]) + 1;
[{
    if ( !isNil QGVAR(fog) || { GVAR(fogEnds) isNotEqualTo (_this select 0) } ) exitWith {};
    GVAR(fogBaseline) = nil;
    GVAR(fogEnds) = nil;
}, [GVAR(fogEnds)], KEEP_TIME] call CBA_fnc_waitAndExecute;
