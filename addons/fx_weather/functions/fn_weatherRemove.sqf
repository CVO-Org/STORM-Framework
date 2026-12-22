#include "..\script_component.hpp"

#define TOLERANCE 0.01

/*
* Author: Zorn
* Server: onRemove of the effect "weather". Everything goes back to the baseline. After a normal transition it is already there,
* after a stop with duration 0 it isn't.
*
* Notes:
* - Clouds may need up to an hour longer. The baseline stays for that time, see storm_fx_weather_fnc_takeBaseline.
*
* Arguments:
* 0: Slot ID <STRING>
* 1: Effect preset <STRING>
*
* Return Value:
* None
*
* Example:
* ["weather", "storm_fx_weather_SnowStorm"] call storm_fx_weather_fnc_weatherRemove
*
* Public: No
*/

if ( isNil QGVAR(transition) ) exitWith {};

if ( !isNil QGVAR(windHandle) ) then {
    [GVAR(windHandle)] call CBA_fnc_removePerFrameHandler;
    GVAR(windHandle) = nil;
};
GVAR(gust) = nil;

{
    private _value = GVAR(baseline) get _x;

    switch ( _x ) do {
        case "overcast": {
            if ( abs (overcastForecast - _value) > TOLERANCE ) then { 0 setOvercast _value };
        };
        case "temperature": {
            // after a normal transition it is already on the way to 0
            if ( !isNil QGVAR(temperature) && { (GVAR(temperature) select 3) isNotEqualTo 0 } ) then { [0, 0] call FUNC(setTemperature) };
        };
        case "wind": {
            // unlocked, so the engine can change it again. ACE continues from here
            setWind [_value select 0, _value select 1, false];
            ace_weather_disableWindSimulation = GVAR(aceWindDisabled);
            GVAR(aceWindDisabled) = nil;
        };
        default { [_x, _value, 0] call FUNC(setValue) };
    };
} forEach keys (GVAR(transition) get "target");

if ( (GVAR(transition) get "activeParams") isNotEqualTo "" ) then { [""] call FUNC(switchRainParams) };
[QGVAR(rainParams)] call CBA_fnc_removeGlobalEventJIP;

// only what the storm has changed
private _values = createHashMap;
{ _values set [_x, GVAR(baseline) get _x] } forEach keys (GVAR(transition) get "target");
[_values, CBA_missionTime, true] call FUNC(sendLocalValues);
[QGVAR(localValues)] call CBA_fnc_removeGlobalEventJIP;

GVAR(lastEnd) = [CBA_missionTime, overcast];
GVAR(transition) = nil;
missionNamespace setVariable [QGVAR(baselineOvercast), nil, true];
