#include "..\script_component.hpp"

/*
* Author: Zorn
* Calculates the signal for ACRE2 during a storm: the same as always, but received weaker.
*
* Notes:
* - ACRE2 calls it several times per second for every radio that is received.
* - The first returned value is the quality, ACRE2 distorts the voice with it. The second one opens the squelch. It stays as it is,
*   because a radio below its squelch is silent. So the storm never cuts off a contact that would be there without it.
*
* Arguments:
* 0: Frequency in MHz <NUMBER>
* 1: Power of the transmitter in mW <NUMBER>
* 2: Receiving radio <STRING>
* 3: Transmitting radio <STRING>
*
* Return Value:
* Quality from 0 to 1, signal in dBm <ARRAY>
*
* Example:
* [30, 5000, "ACRE_PRC343_ID_1", "ACRE_PRC343_ID_2"] call storm_sfx_interference_fnc_acreSignal
*
* Public: No
*/

// the function from before may have wrapped ours in the meantime. Then we call ourselves: go straight to ACRE2
if ( !isNil QGVAR(acreIsRunning) ) exitWith { _this call acre_sys_signal_fnc_getSignalCore };
GVAR(acreIsRunning) = true;

private _before = missionNamespace getVariable [QGVAR(acreBefore), {}];
private _signal = if ( _before isEqualTo {} ) then {
    _this call acre_sys_signal_fnc_getSignalCore
} else {
    _this call _before
};
GVAR(acreIsRunning) = nil;

_signal params ["_quality", "_dBm"];

[_quality * (1 - (missionNamespace getVariable [QGVAR(acreLoss), 0])), _dBm]
