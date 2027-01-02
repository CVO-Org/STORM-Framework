#include "..\script_component.hpp"

/*
* Author: Zorn
* onUpdate of the effect "interference": sets compass and radios for the current intensity. Runs every second, so a changed setting
* works at once. The failures of the devices have their own timer, see storm_sfx_interference_fnc_tick.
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

GVAR(intensity) = _intensity;

private _angle = if ( SET(compass) ) then { (GVAR(preset) get "compassangle") * _intensity } else { 0 };
private _pauseMin = (GVAR(preset) get "compasspausemin") max 0.1;
private _pauseMax = (GVAR(preset) get "compasspausemax") max _pauseMin;

[_angle, _pauseMin, _pauseMax] call FUNC(setCompass);

private _loss = if ( SET(radio) ) then { (GVAR(preset) get "radioloss") * _intensity } else { 0 };
private _fading = GVAR(preset) get "radiofading";

[_loss * (1 - _fading * (1 - ([] call FUNC(getRadioFade))))] call FUNC(setRadio);
