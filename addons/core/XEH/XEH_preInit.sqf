#include "..\script_component.hpp"


#include "initSettings.inc.sqf"
#include "initKeybinds.inc.sqf"


// values of the world that effects can follow, see storm_core_fnc_getSignal
GVAR(signals) = createHashMapFromArray [["wind", { vectorMagnitude wind }]];

// number of the newest state this machine has seen
GVAR(revision) = 0;

// in preInit, because CBA sends the stored JIP events one frame after its postInit
[QGVAR(update), FUNC(handleUpdate)] call CBA_fnc_addEventHandler;

// in multiplayer, the clouds of the clients are behind those of the server
[QGVAR(askOvercast), {
    params ["_variable"];
    if ( hasInterface ) then { [QGVAR(answerOvercast), [_variable, overcast]] call CBA_fnc_serverEvent };
}] call CBA_fnc_addEventHandler;

if ( isServer ) then {
    // the editor makes its own list, see storm_modules_fnc_addPresets. A mission starts without it
    GVAR(addedPresets) = nil;
    GVAR(addedStorms) = nil;

    // requests from init.sqf or initServer.sqf wait, see storm_core_fnc_handleEarly. One frame longer than the modules
    GVAR(early) = [];
    [{ CBA_missionTime > 0 }, { [FUNC(handleEarly)] call CBA_fnc_execNextFrame }] call CBA_fnc_waitUntilAndExecute;

    {
        _x params ["_event", "_function"];
        [_event, {
            if ( isNil QGVAR(early) ) exitWith { _this call _thisArgs };
            GVAR(early) pushBack [_thisArgs, _this];
        }, _function] call CBA_fnc_addEventHandlerArgs;
    } forEach [
        [QGVAR(request), FUNC(handleRequest)],
        [QGVAR(stop),    FUNC(handleStop)]
    ];

    // an answer that comes too late is ignored
    [QGVAR(answerOvercast), {
        params ["_variable", "_overcast"];
        (missionNamespace getVariable [_variable, []]) pushBack _overcast;
    }] call CBA_fnc_addEventHandler;
};

// An earthquake of the Zeus module of ZEN is something loud too, see storm_core_noise in docs/DESIGN.md. ZEN is optional and only
// the name of its event is used. It tells the players within its radius and not the server, so each of them tells the server
// where they are. The strength is 0 to 3
if ( hasInterface ) then {
    ["zen_common_earthquake", {
        params [ ["_strength", 0, [0]] ];
        [QGVAR(noise), [getPosASL player, "earthquake", _strength]] call CBA_fnc_serverEvent;
    }] call CBA_fnc_addEventHandler;
};
