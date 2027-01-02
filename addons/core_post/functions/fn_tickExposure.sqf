#include "..\script_component.hpp"

// Aperture that the game would choose: up to NIGHT nothing changes, from DAY on it is the full effect
#define NIGHT 5
#define DAY 20

// share of the way to a new value in one second
#define SPEED 1.5

// below this, the game chooses alone
#define LEAST 1.02

/*
* Author: Zorn
* Client: runs every frame while a storm darkens the picture. Follows the aperture that the game would choose by itself, so the eyes
* still get used to a dark house or a bright place. Ends itself after the last slot.
*
* Arguments:
* 0: Not used
* 1: Handle of the per-frame handler <NUMBER>
*
* Return Value:
* None
*
* Example:
* [storm_core_post_fnc_tickExposure, 0] call CBA_fnc_addPerFrameHandler
*
* Public: No
*/

params ["", "_handle"];

if ( isNil QGVAR(exposures) ) exitWith {
    setAperture -1;
    GVAR(exposure) = nil;
    [_handle] call CBA_fnc_removePerFrameHandler;
};

private _estimated = (apertureParams select 2) max 0.01;
private _light = linearConversion [ln NIGHT, ln DAY, ln _estimated, 0, 1, true];
private _wanted = 1 + (selectMax values GVAR(exposures) - 1) * _light;
// night vision and thermal sights have their own exposure
if ( currentVisionMode focusOn > 0 ) then { _wanted = 1 };

private _exposure = GETMGVAR(exposure,1);
_exposure = _exposure + (_wanted - _exposure) * ((diag_deltaTime * SPEED) min 1);
GVAR(exposure) = _exposure;
setAperture ([-1, _estimated * _exposure] select (_exposure > LEAST));
