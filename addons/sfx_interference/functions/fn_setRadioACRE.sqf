#include "..\script_component.hpp"

/*
* Author: Zorn
* Puts our signal function in front of the one of ACRE2, or takes it away again.
*
* Notes:
* - ACRE2 has one place for a function that calculates the signal. If a mission or a mod already uses it, ours calls that one.
* - If somebody else puts a function there during the storm, ours goes in front of it with the next update, and it stays after the storm.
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

private _current = missionNamespace getVariable ["acre_sys_signal_customSignalFunc", {}];
private _isOurs = _current isEqualTo FUNC(acreSignal);

if ( _loss <= 0 ) exitWith {
    if ( _isOurs ) then { [GVAR(acreBefore)] call acre_api_fnc_setCustomSignalFunc };
    GVAR(acreBefore) = nil;
    GVAR(acreLoss)   = nil;
};

GVAR(acreLoss) = _loss;
if ( _isOurs ) exitWith {};

GVAR(acreBefore) = _current;
[FUNC(acreSignal)] call acre_api_fnc_setCustomSignalFunc;
