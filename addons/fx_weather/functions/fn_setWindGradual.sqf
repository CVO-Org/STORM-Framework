#include "..\script_component.hpp"

/*
* Author: Zorn
* Function to change the wind vector, either instantly or gradually over time.
*
* Server only. Wind is always set as forced.
* setWind has no transition time, so x and y are interpolated linearly and applied every frame,
* as steps of e.g. 1s are visible in vegetation. Retargeting during an ongoing transition continues smoothly from the current value.
* Pauses the ACE wind simulation (ace_weather_disableWindSimulation) during the transition and restores its previous state afterwards.
*
* Arguments:
* 0: Target wind vector [x, y] in m/s, additional elements are ignored <ARRAY> (default: [0, 0])
* 1: Duration of the transition in seconds, 0 or less is instant <NUMBER> (default: 0)
*
* Return Value:
* None
*
* Example:
* [[5, -3]] call FUNC(setWindGradual);         // instantly set wind to 5 m/s east, 3 m/s south
* [[10, 0], 300] call FUNC(setWindGradual);    // transition to 10 m/s east over 5 minutes
*
* Public: No
*/

if !(isServer) exitWith {};

params [ ["_target", [0, 0], [[]]], ["_duration", 0, [0]] ];
_target params [ ["_targetX", 0, [0]], ["_targetY", 0, [0]] ];

if (_duration <= 0) exitWith {
    // set wind instantly
    setWind [_targetX, _targetY, true];
    GVAR(WindInProgress) = nil;
    if (!isNil QGVAR(WindPFH)) then {
        GVAR(WindPFH) call CBA_fnc_removePerFrameHandler;
        GVAR(WindPFH) = nil;
    };
    if (!isNil QGVAR(WindAceFlag)) then {
        ace_weather_disableWindSimulation = GVAR(WindAceFlag);
        GVAR(WindAceFlag) = nil;
    };
};

// interpolate an ongoing transition to get the exact current wind
private _start = if (isNil QGVAR(WindInProgress)) then {
    [wind#0, wind#1, 0]
} else {
    private _map = GVAR(WindInProgress);
    vectorLinearConversion [_map get "startTime", _map get "endTime", CBA_missionTime, _map get "startWind", _map get "endWind", true]
};

// pause ACE wind simulation, remember its previous state only at the start of a transition
// only read by ace_weather_fnc_updateWind/updateWeather on the server, no need to broadcast
if (isNil QGVAR(WindAceFlag)) then {
    // ACE treats nil and false the same
    GVAR(WindAceFlag) = missionNamespace getVariable ["ace_weather_disableWindSimulation", false];
};
ace_weather_disableWindSimulation = true;

// Define New target
GVAR(WindInProgress) = createHashMapFromArray [
    ["startTime", CBA_missionTime],
    ["endTime", CBA_missionTime + _duration],

    ["startWind", _start],
    ["endWind", [_targetX, _targetY, 0]]
];

if (isNil QGVAR(WindPFH)) then {
    // Start PFH when needed
    GVAR(WindPFH) = [
        {
            private _map = GVAR(WindInProgress);
            private _endTime = _map get "endTime";

            private _wind = vectorLinearConversion [_map get "startTime", _endTime, CBA_missionTime, _map get "startWind", _map get "endWind", true];
            setWind [_wind#0, _wind#1, true];

            if (CBA_missionTime > _endTime) then {
                GVAR(WindInProgress) = nil;
                GVAR(WindPFH) = nil;
                (_this#1) call CBA_fnc_removePerFrameHandler;

                ace_weather_disableWindSimulation = GVAR(WindAceFlag);
                GVAR(WindAceFlag) = nil;
            };
        },
        0
    ] call CBA_fnc_addPerFrameHandler;
};
