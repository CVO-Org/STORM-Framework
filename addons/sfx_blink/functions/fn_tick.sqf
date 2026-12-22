#include "..\script_component.hpp"

// every pause is up to 40 % shorter or longer, so that nobody can count along
#define VARIATION 0.4

/*
* Author: Zorn
* The timer, twice per second: starts a blink once the pause of a slot is over.
* The pause is compared with the intensity of this moment, so it gets shorter while a storm builds up.
*
* Notes:
* - Only checks the player when a blink is due. If they can't blink or are protected, a new pause begins.
* - CBA_missionTime runs faster with accelerated time, so the shortest pause is checked in real time as well.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_sfx_blink_fnc_tick
*
* Public: No
*/

// A blink ends by itself. If it doesn't, a script error has stopped it
if ( !isNil QGVAR(blink) ) exitWith {
    if ( diag_tickTime > (GVAR(blink) get "start") + 2 * MAX_DURATION ) then { [] call FUNC(endBlink) };
};

if ( diag_tickTime < GVAR(lastBlink) + MIN_PAUSE ) exitWith {};

{
    private _intensity = _y get "intensity";
    if ( _intensity <= 0 ) then { continue };

    private _preset = _y get "preset";
    private _pause = [_preset, _intensity, _y get "variation"] call FUNC(getPause);
    if ( CBA_missionTime < (_y get "pauseStart") + _pause ) then { continue };

    _y set ["pauseStart", CBA_missionTime];
    _y set ["variation",  1 - VARIATION + random (2 * VARIATION)];

    if ( SET(strength) > 0 && { [] call FUNC(canBlink) } && { [player] call EFUNC(core,isExposed) } ) exitWith {
        [_preset get "duration", (_preset get "darkness") * SET(strength), (_preset get "blur") * SET(strength)] call FUNC(startBlink);
    };
} forEach GVAR(slots);
