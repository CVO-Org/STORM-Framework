#include "..\script_component.hpp"

/*
* Author: Zorn
* Sends the input of the storm module to core. Works on any machine.
*
* Arguments:
* 0: End the storm. Storm, intensity and modifiers are ignored then <BOOL>
* 1: Storm <STRING>
* 2: Duration in seconds <NUMBER>
* 3: Intensity, 0..1 <NUMBER>
* 4: Modifiers, see storm_core_fnc_request <ARRAY>
*
* Return Value:
* None
*
* Example:
* [false, "Snowstorm", 600, 0.75, []] call storm_modules_fnc_send
*
* Public: No
*/

params ["_stop", "_storm", "_duration", "_intensity", "_modifiers"];

if ( _stop ) exitWith { [_duration] call EFUNC(core,stop) };

[_storm, _duration, _intensity, _modifiers] call EFUNC(core,request);
