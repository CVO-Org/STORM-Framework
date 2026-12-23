#include "..\script_component.hpp"


#include "initSettings.inc.sqf"
#include "initKeybinds.inc.sqf"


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

    [QGVAR(request), FUNC(handleRequest)] call CBA_fnc_addEventHandler;
    [QGVAR(stop),    FUNC(handleStop)]    call CBA_fnc_addEventHandler;

    // an answer that comes too late is ignored
    [QGVAR(answerOvercast), {
        params ["_variable", "_overcast"];
        (missionNamespace getVariable [_variable, []]) pushBack _overcast;
    }] call CBA_fnc_addEventHandler;
};
