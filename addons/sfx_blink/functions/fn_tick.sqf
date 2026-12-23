#include "..\script_component.hpp"

/*
* Author: Zorn
* Client, twice per second: the eye irritation of the player. It rises while they are exposed, falls in cover, makes the
* lids close a bit (squinting), and starts a series of blinks above SERIES_UPPER.
*
* Notes:
* - Reset on death, respawn and a change of unit. Frozen while the player can't blink (Zeus, spectator, map, unconscious).
* - The rate is scaled by the client setting, so 0 % never irritates the eyes.
* - Ends itself once there is neither a storm nor the background setting, and the eyes have recovered.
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
if ( !isNil QGVAR(blink) && { diag_tickTime > (GVAR(blink) get "start") + 2 * MAX_DURATION } ) then { [true] call FUNC(endBlink) };

// the same for a series that waits for its next blink
if ( GVAR(series) && { isNil QGVAR(blink) } && { diag_tickTime > GVAR(lastBlinkEnd) + MIN_PAUSE } ) then { [] call FUNC(endSeries) };

// new unit, death or respawn: fresh eyes
if ( player isNotEqualTo GVAR(unit) || { !alive player } ) then {
    GVAR(irritation) = 0;
    GVAR(dust) = 0;
    GVAR(unit) = player;
    if ( GVAR(series) ) then { [] call FUNC(endSeries) };
};

([] call FUNC(getSource)) params ["_rate", "_preset", "_intensity"];
GVAR(preset) = _preset;

private _canBlink = [] call FUNC(canBlink);

// nothing irritates the eyes any more: they recover fast, also in Zeus or as a spectator, so the timer can end
private _decay = [DECAY, DECAY_CALM] select (_rate <= 0);
if ( !_canBlink && { _rate <= 0 } ) then { GVAR(irritation) = (GVAR(irritation) - _decay * TICK) max 0 };

if ( _canBlink ) then {
    private _strength = SET(strength);

    if ( _rate > 0 && { _strength > 0 } && { [player] call EFUNC(core,isExposed) } ) then {
        if ( GVAR(series) ) then { _rate = _rate * SERIES_RATE };
        GVAR(irritation) = (GVAR(irritation) + _rate * _strength * TICK) min IRRITATION_MAX;
    } else {
        GVAR(irritation) = (GVAR(irritation) - _decay * TICK) max 0;
    };

    [] call FUNC(addDust);

    if ( !GVAR(series) && { _strength > 0 } && { isNil QGVAR(blink) } && { GVAR(irritation) >= SERIES_UPPER } && { diag_tickTime >= GVAR(lastSeries) + MIN_PAUSE } ) then {
        [] call FUNC(startSeries);
    };
};

// a blink draws the lids itself. In the gap of a double blink they stay half closed for the next one
if ( isNil QGVAR(blink) && { !(GVAR(series) && GVAR(fastBlink)) } ) then {
    [[0, [] call FUNC(getSquint)] select _canBlink, SQUINT_ALPHA] call FUNC(showLids);
};

if ( isNil QGVAR(slots) && { !SET(background) } && { GVAR(irritation) <= 0 } && { !GVAR(series) } && { isNil QGVAR(blink) } ) then {
    [] call FUNC(stopTick);
};
