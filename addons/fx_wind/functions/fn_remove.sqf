#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: onRemove of the effect "wind". The wind from before the storm comes back. After a normal transition it is already there,
* after a stop with duration 0 it isn't.
*
* Notes:
* - The baseline stays for a storm that starts right after this one, see storm_fx_wind_fnc_apply.
*
* Arguments:
* 0: Slot ID <STRING>
* 1: Effect preset <STRING>
*
* Return Value:
* None
*
* Example:
* ["wind", "storm_fx_wind_Default"] call storm_fx_wind_fnc_remove
*
* Public: No
*/

if ( isNil QGVAR(transition) ) exitWith {};

if ( GVAR(transition) get "setsWind" ) then {
    [GVAR(windHandle)] call CBA_fnc_removePerFrameHandler;
    GVAR(windHandle) = nil;
    GVAR(gust) = nil;

    // unlocked, so the engine can change it again. ACE continues from here
    (GVAR(baseline) get "wind") params ["_east", "_north"];
    setWind [_east, _north, false];
    ace_weather_disableWindSimulation = GVAR(aceWindDisabled);
    GVAR(aceWindDisabled) = nil;
};

if ( "engineGusts" in GVAR(transition) ) then {
    [QGVAR(engineGusts), [GVAR(baseline) get "gusts", CBA_missionTime, true]] call CBA_fnc_globalEvent;
    [QGVAR(engineGusts)] call CBA_fnc_removeGlobalEventJIP;
};

GVAR(lastEnd) = CBA_missionTime;
GVAR(transition) = nil;
