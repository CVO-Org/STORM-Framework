#include "..\script_component.hpp"

/*
* Author: Zorn
* Sends the input of the storm module to core. Works on any machine.
*
* Arguments:
* 0: End the storm. Preset and intensity are ignored then <BOOL>
* 1: Storm preset <STRING>
* 2: Duration in seconds <NUMBER>
* 3: Intensity, 0..1 <NUMBER>
* 4: Effect presets instead of those of the storm <ARRAY>
*
* Return Value:
* None
*
* Example:
* [false, "storm_presets_SnowStorm", 600, 0.75, []] call storm_modules_fnc_send
*
* Public: No
*/

params ["_stop", "_preset", "_duration", "_intensity", "_effectPresets"];

if ( _stop ) exitWith { [_duration] call EFUNC(core,stop) };

[_preset, _duration, _intensity, _effectPresets] call EFUNC(core,request);
