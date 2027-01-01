#include "..\script_component.hpp"

/*
* Author: Zorn
* A value of the world right now that effects can follow, with or without a storm. A storm only changes the world, the effects react to it.
*
* Notes:
* - storm_core_signals holds name -> code that returns the value. They are registered in preInit, on every machine.
* - "wind": wind speed in m/s. The game sends the wind of the server to all clients.
*
* Arguments:
* 0: Signal, not case-sensitive <STRING>
*
* Return Value:
* Value, 0 if there is no such signal <NUMBER>
*
* Example:
* ["wind"] call storm_core_fnc_getSignal
*
* Public: Yes
*/

params [ ["_signal", "", [""]] ];

_signal = toLowerANSI _signal;
if !( _signal in GVAR(signals) ) then {
    WARNING_2("There is no signal '%1', only %2",_signal,keys GVAR(signals));
    // effects ask all the time, so the line above comes only once
    GVAR(signals) set [_signal, { 0 }];
};

[] call (GVAR(signals) get _signal)
