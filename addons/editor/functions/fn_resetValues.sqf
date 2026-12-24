#include "..\script_component.hpp"

/*
* Author: Zorn
* Sets every value of the preset shown in the effects area back to that of the preset.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_editor_fnc_resetValues
*
* Public: No
*/

private _display = findDisplay IDD_EDITOR;
private _settings = uiNamespace getVariable [EDITOR_SETTINGS, createHashMap];
private _active = (_settings getOrDefault ["active", createHashMap]) getOrDefault [_settings getOrDefault ["effect", ""], ""];
if ( _active isEqualTo "" ) exitWith {};

(_settings getOrDefault ["values", createHashMap]) deleteAt toLowerANSI _active;

[_display] call FUNC(fillEffects);
[_display] call FUNC(showEffect);
["effects", ""] call FUNC(changed);
