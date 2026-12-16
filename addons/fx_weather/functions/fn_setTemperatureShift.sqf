#include "..\script_component.hpp"

/*
* Author: Zorn
* Function to apply changes to the ACE Weather Temperature system, either instantly or over time.
*
* Server only. Retargeting during an ongoing transition continues smoothly from the current value.
* Overwrites ace_weather_temperatureShift, ACE's random per-mission shift (Gauss(0, 4), rolled on CBA_settingsInitialized).
* Delegates to ace_weather_fnc_setTemperatureShift when available (acemod/ACE3#11533).
*
* Arguments:
* 0: Target temperature shift in °C (ace_weather_temperatureShift) <NUMBER> (default: 0)
* 1: Duration of the transition in seconds, less than 1 is instant <NUMBER> (default: 0)
*
* Return Value:
* None
*
* Example:
* [-5] call FUNC(setTemperatureShift);        // instantly set temperature shift to -5°C
* [10, 600] call FUNC(setTemperatureShift);   // transition to +10°C over 10 minutes
*
* Public: No
*/

if !(isServer) exitWith {};

params [ ["_target", 0, [0]], ["_duration", 0, [0]] ];

if (!isNil "ace_weather_fnc_setTemperatureShift") exitWith {
    [_target, _duration] call ace_weather_fnc_setTemperatureShift;
};

if (_duration < 1) exitWith {
    // set temperatureShift instantly
    ace_weather_temperatureShift = _target;
    GVAR(TemperatureShiftInProgress) = nil;
    if (!isNil QGVAR(TemperatureShiftPFH)) then {
        GVAR(TemperatureShiftPFH) call CBA_fnc_removePerFrameHandler;
        GVAR(TemperatureShiftPFH) = nil;
    };
};

// interpolate an ongoing transition to get the exact current shift
private _start = if (isNil QGVAR(TemperatureShiftInProgress)) then {
    missionNamespace getVariable ["ace_weather_temperatureShift", 0]
} else {
    private _map = GVAR(TemperatureShiftInProgress);
    linearConversion [_map get "startTime", _map get "endTime", CBA_missionTime, _map get "startTemp", _map get "endTemp", true]
};

// Define New target
GVAR(TemperatureShiftInProgress) = createHashMapFromArray [
    ["startTime", CBA_missionTime],
    ["endTime", CBA_missionTime + _duration],

    ["startTemp", _start],
    ["endTemp", _target]
];

if (isNil QGVAR(TemperatureShiftPFH)) then {
    // Start PFH when needed
    GVAR(TemperatureShiftPFH) = [
        {
            private _map = GVAR(TemperatureShiftInProgress);
            private _endTime = _map get "endTime";

            // only read by ace_weather_fnc_updateTemperature on the server, no need to broadcast
            ace_weather_temperatureShift = linearConversion [_map get "startTime", _endTime, CBA_missionTime, _map get "startTemp", _map get "endTemp", true];

            if (CBA_missionTime > _endTime) then {
                GVAR(TemperatureShiftInProgress) = nil;
                GVAR(TemperatureShiftPFH) = nil;
                (_this#1) call CBA_fnc_removePerFrameHandler;
            };
        },
        1
    ] call CBA_fnc_addPerFrameHandler;
};
