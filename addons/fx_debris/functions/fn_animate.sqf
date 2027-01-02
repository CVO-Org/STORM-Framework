#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: runs every frame while there are objects, and ends itself after the last one.
*
* Arguments:
* 0: Not used
* 1: Handle of the per-frame handler <NUMBER>
*
* Return Value:
* None
*
* Example:
* [storm_sfx_debris_fnc_animate, 0] call CBA_fnc_addPerFrameHandler
*
* Public: No
*/

params ["", "_handle"];

{ [_x] call FUNC(animateObject) } forEach GVAR(objects);
GVAR(objects) = GVAR(objects) select { (_x get "phase") isNotEqualTo PHASE_DONE };

if ( GVAR(objects) isEqualTo [] ) then {
    GVAR(objects) = nil;
    [_handle] call CBA_fnc_removePerFrameHandler;
};
