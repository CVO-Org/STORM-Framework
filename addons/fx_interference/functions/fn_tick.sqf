#include "..\script_component.hpp"

// every pause is up to 50 % shorter or longer, so that nobody can count along
#define VARIATION 0.5

/*
* Author: Zorn
* Timer of the failures. It runs four times per second, compares times, and starts and ends the failures.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_sfx_interference_fnc_tick
*
* Public: No
*/

private _isOn = SET(devices) && { GVAR(intensity) > 0 };

if ( !isNil QGVAR(failure) ) exitWith {
    if ( !_isOn || { diag_tickTime >= GVAR(failure) get "end" } ) then { [] call FUNC(endFailure) };
};

if ( !_isOn || { (GVAR(preset) get "panels") <= 0 && { (GVAR(preset) get "vision") <= 0 } } ) exitWith {};
if ( diag_tickTime < GVAR(lastFailure) + ([GVAR(preset), GVAR(intensity), GVAR(variation)] call FUNC(getFailurePause)) ) exitWith {};

GVAR(variation) = 1 - VARIATION + random (2 * VARIATION);

private _shortest = GVAR(preset) get "failuretimemin";
private _longest = GVAR(preset) get "failuretimemax";
[_shortest + random ((_longest - _shortest) max 0) * GVAR(intensity)] call FUNC(startFailure);
