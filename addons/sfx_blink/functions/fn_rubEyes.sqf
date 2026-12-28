#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: the player rubs their eyes, with the key or the ACE action. Takes the grit out of the eyes and most of the irritation.
* The eyes are closed for a moment, and a running series of blinks ends.
*
* Arguments:
* None
*
* Return Value:
* The eyes were rubbed <BOOL>
*
* Example:
* [] call storm_sfx_blink_fnc_rubEyes
*
* Public: No
*/

if !( [] call FUNC(canRub) ) exitWith { false };

GVAR(lastRub) = diag_tickTime;

// the lids go on from where they are
private _from = [] call FUNC(getLidsNow);
[true] call FUNC(endBlink);
if ( GVAR(series) ) then { [] call FUNC(endSeries) };

GVAR(keyLeft) = nil;
GVAR(grit)    = 0;
GVAR(held)    = 0;
GVAR(delayed) = false;
[RUB_RELIEF] call FUNC(relieve);

// the same gesture as wiping the goggles in ACE, which also only plays with the rifle in the hands
if ( !isNil "ace_common_fnc_doGesture" && { stance player isNotEqualTo "PRONE" } && { primaryWeapon player isNotEqualTo "" } && { currentWeapon player isEqualTo primaryWeapon player } ) then {
    [player, "gestureWipeFace"] call ace_common_fnc_doGesture;
};

// a blink counts from where squinting leaves the lids, and that is less now
private _squint = [] call FUNC(getSquint);
_from = ((_from - _squint) / (1 - _squint)) max 0;
[RUB_DURATION, 1, _from min 0.9, 0, 1, 0] call FUNC(startBlink);
// at once, or the eyes would be open for a frame
[] call FUNC(blinkFrame);
true
