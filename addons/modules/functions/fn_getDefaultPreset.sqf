#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns the storm that a new module in Eden starts with: the first one of the list.
*
* Arguments:
* None
*
* Return Value:
* Storm preset, "" if there is none <STRING>
*
* Example:
* [] call storm_modules_fnc_getDefaultPreset
*
* Public: No
*/

private _presets = ["CfgStorm_Presets"] call EFUNC(core,listPresets);

(_presets param [0, [""]]) select 0
