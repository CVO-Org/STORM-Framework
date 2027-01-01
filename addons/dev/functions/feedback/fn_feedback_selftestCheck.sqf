#include "..\..\script_component.hpp"

/*
* Author: Zorn
* One check of the self test, written the way tools\autotest.ps1 reads it. A failed one fails the self test.
*
* Arguments:
* 0: Passed <BOOL>
* 1: What was checked <STRING>
*
* Return Value:
* None
*
* Example:
* [true, "all storms are in the list"] call storm_dev_fnc_feedback_selftestCheck;
*
* Public: No
*/

params ["_passed", "_text"];

if !( _passed ) then { GVAR(feedback_selftestFails) = GVAR(feedback_selftestFails) + 1 };
diag_log text format ["[ AUTOTEST ] [ %1 ] %2", ["FAIL    ", "PASS    "] select _passed, _text];
