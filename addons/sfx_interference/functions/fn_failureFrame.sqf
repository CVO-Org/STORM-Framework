#include "..\script_component.hpp"

// how bright the noise is on the dark picture
#define BRIGHTNESS 0.5

/*
* Author: Zorn
* Runs every frame of a failure: shows the noise while the player looks through something electronic, and hides it otherwise.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_sfx_interference_fnc_failureFrame
*
* Public: No
*/

private _display = uiNamespace getVariable [QGVAR(display), displayNull];
if ( isNull _display ) exitWith {};

private _strength = if ( [] call FUNC(isPictureDisturbed) ) then { GVAR(failure) get "vision" } else { 0 };

(_display displayCtrl 1) ctrlSetBackgroundColor [0, 0, 0, _strength];

// the picture is twice as large as the screen: any place up to one screen to the left and up covers it
private _noise = _display displayCtrl 2;
_noise ctrlSetTextColor [1, 1, 1, _strength * BRIGHTNESS];
_noise ctrlSetPosition [safeZoneXAbs - random safeZoneWAbs, safeZoneY - random safeZoneH];
_noise ctrlCommit 0;
