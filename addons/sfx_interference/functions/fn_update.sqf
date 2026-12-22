#include "..\script_component.hpp"

/*
* Author: Zorn
* onUpdate of the effect "interference": sets the compass for the current intensity. Runs every second, so a changed setting works at once.
*
* Arguments:
* 0: Slot ID <STRING>
* 1: Effect preset <STRING>
* 2: Current intensity <NUMBER>
*
* Return Value:
* None
*
* Example:
* ["interference", "storm_sfx_interference_Heavy", 0.5] call storm_sfx_interference_fnc_update
*
* Public: No
*/

params ["", "", "_intensity"];

private _angle = if ( SET(compass) ) then { (GVAR(preset) get "compassangle") * _intensity } else { 0 };
private _pauseMin = (GVAR(preset) get "compasspausemin") max 0.1;
private _pauseMax = (GVAR(preset) get "compasspausemax") max _pauseMin;

[_angle, _pauseMin, _pauseMax] call FUNC(setCompass);
