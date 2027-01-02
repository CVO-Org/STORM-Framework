#include "..\script_component.hpp"

/*
* Author: Zorn
* Puts our signal function in front of the one of ACRE2, or takes it away again.
*
* Notes:
* - ACRE2 has one place for a function that calculates the signal. If a mission or a mod already uses it, ours calls that one.
* - If somebody else puts a function there during the storm, it stays. If it calls ours, the signal is still weaker. Otherwise ACRE2 is
*   normal until the place is free again.
*
* Arguments:
* 0: How much weaker the signal is, 0 (normal) to 1 <NUMBER>
*
* Return Value:
* None
*
* Example:
* [0.5] call storm_sfx_interference_fnc_setRadioACRE
*
* Public: No
*/

params ["_loss"];

// only for the case that an error has stopped our signal function halfway
GVAR(acreIsRunning) = nil;

private _current = missionNamespace getVariable ["acre_sys_signal_customSignalFunc", {}];
private _isOurs = !isNil QGVAR(acreFunction) && { _current isEqualTo GVAR(acreFunction) };

if ( _loss <= 0 ) exitWith {
    GVAR(acreLoss) = nil;
    if ( _isOurs ) then {
        [GVAR(acreBefore)] call acre_api_fnc_setCustomSignalFunc;
        _current = {};
    };
    // somebody else has the place and may still call ours: it goes on without a loss, and needs to know the one from before
    if ( _current isNotEqualTo {} ) exitWith {};
    GVAR(acreBefore)   = nil;
    GVAR(acreFunction) = nil;
};

GVAR(acreLoss) = _loss;
if ( _isOurs ) exitWith {};
if ( !isNil QGVAR(acreBefore) && { _current isNotEqualTo {} } && { _current isNotEqualTo GVAR(acreBefore) } ) exitWith {};

// Not the function itself: it is final, and would make the variable of ACRE2 final as well. Nobody could change it again
GVAR(acreFunction) = { _this call FUNC(acreSignal) };
GVAR(acreBefore) = _current;
[GVAR(acreFunction)] call acre_api_fnc_setCustomSignalFunc;
