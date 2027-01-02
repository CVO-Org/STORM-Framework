#include "..\script_component.hpp"

// below the first frame rate the amount goes down, above the second one it comes back. In between it stays, so that it
// doesn't go up and down all the time
#define FPS_LOW 30
#define FPS_HIGH 40
#define STEP 0.05
#define FACTOR_MIN 0.5

/*
* Author: Zorn
* Once per second while there are sources: adapts the particle amount to the frame rate in small steps.
* The factor is multiplied with the client setting for the amount and never goes below a half.
*
* Arguments:
* 0: Frames per second <NUMBER>
*
* Return Value:
* None
*
* Example:
* [diag_fps] call storm_core_particle_fnc_adaptAmount
*
* Public: No
*/

params ["_fps"];

if !( SET(adaptive) ) exitWith { GVAR(fpsFactor) = 1 };

private _factor = GETMGVAR(fpsFactor,1);
if ( _fps < FPS_LOW )  then { _factor = _factor - STEP };
if ( _fps > FPS_HIGH ) then { _factor = _factor + STEP };

GVAR(fpsFactor) = (_factor max FACTOR_MIN) min 1;
