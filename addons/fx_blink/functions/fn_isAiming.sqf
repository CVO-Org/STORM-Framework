#include "..\script_component.hpp"

/*
* Author: Zorn
* If the player concentrates on a target: they look through the sight, or hold the key that zooms in.
*
* Arguments:
* None
*
* Return Value:
* Aiming <BOOL>
*
* Example:
* [] call storm_sfx_blink_fnc_isAiming
*
* Public: No
*/

cameraView isEqualTo "GUNNER" || { inputAction "zoomTemp" > 0 }
