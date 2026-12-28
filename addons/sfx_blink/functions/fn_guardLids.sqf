#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: a timer of its own that takes the lids away if nothing shows them any more. Every blink frame and every run of the timer of the
* eye irritation shows them again. So a script error in there never leaves the player with closed eyes.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [storm_sfx_blink_fnc_guardLids, 0.5] call CBA_fnc_addPerFrameHandler
*
* Public: No
*/

if ( diag_tickTime > GETMGVAR(lidsShown,0) + LID_TIMEOUT ) then { [] call FUNC(clearLids) };
