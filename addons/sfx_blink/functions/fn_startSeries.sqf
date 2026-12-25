#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: starts a series of blinks. It goes on until the eye irritation is below SERIES_LOWER.
* With KAT, the eyes may get dust in them: once per series the client raises the event of ACE goggles, and KAT rolls
* with its own settings. Without a listener nothing happens.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_sfx_blink_fnc_startSeries
*
* Public: No
*/

GVAR(series)    = true;
GVAR(delayed)   = false;
GVAR(fastBlink) = false;
GVAR(seriesId)  = GETMGVAR(seriesId,0) + 1;
GVAR(lastBlinkEnd) = diag_tickTime;

["ace_goggles_effect", [player, "dust"]] call CBA_fnc_localEvent;

// eyes that were kept open while aiming start with a harder blink
[GVAR(seriesId), 0, GVAR(held) / HOLD_MAX] call FUNC(nextBlink);
