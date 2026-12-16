#include "..\script_component.hpp"


#include "initSettings.inc.sqf"
#include "initKeybinds.inc.sqf"


// in preInit, because CBA sends the stored JIP events one frame after its postInit
[QGVAR(rainParams),  FUNC(applyRainParams)]  call CBA_fnc_addEventHandler;
[QGVAR(localValues), FUNC(applyLocalValues)] call CBA_fnc_addEventHandler;

// a dedicated server doesn't know the rain parameters, so it asks a client
[QGVAR(askRainParams), { [QGVAR(answerRainParams), [rainParams]] call CBA_fnc_serverEvent }] call CBA_fnc_addEventHandler;

if ( isServer ) then {
    // only while they are missing: an answer that comes after the switch would hold the values of the storm
    [QGVAR(answerRainParams), {
        params ["_rainParams"];
        if ( isNil QGVAR(baseline) || { "rainParams" in GVAR(baseline) } ) exitWith {};
        if ( isNil QGVAR(transition) || { (GVAR(transition) get "activeParams") isNotEqualTo "" } ) exitWith {};
        GVAR(baseline) set ["rainParams", _rainParams];
    }] call CBA_fnc_addEventHandler;
};
