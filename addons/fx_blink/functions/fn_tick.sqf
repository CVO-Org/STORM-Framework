#include "..\script_component.hpp"

/*
* Author: Zorn
* Client, twice per second: the eye irritation of the player. It rises while they are exposed, falls in cover, makes the
* lids close a bit (squinting), brings tears, and starts a series of blinks above SERIES_UPPER.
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
    GVAR(grit) = 0;
    GVAR(dust) = 0;
    GVAR(unit) = player;
    if ( GVAR(series) ) then { [] call FUNC(endSeries) };
    GVAR(held) = 0;
    GVAR(delayed) = false;
};

([] call FUNC(getSource)) params ["", ["_preset", createHashMap], ["_intensity", 0]];
private _rate = _intensity * (_preset getOrDefault ["irritation", 0]);
GVAR(preset) = _preset;

private _canBlink = [] call FUNC(canBlink);

// nothing irritates the eyes any more: they recover fast, also in Zeus or as a spectator, so the timer can end
private _isCalm = _rate <= 0;
private _fnc_recover = {
    GVAR(grit) = (GVAR(grit) - ([GRIT_DECAY, GRIT_DECAY_CALM] select _isCalm) * TICK) max 0;
    [([DECAY, DECAY_CALM] select _isCalm) * TICK] call FUNC(relieve);
};
if ( !_canBlink && _isCalm ) then { call _fnc_recover };

if ( _canBlink ) then {
    private _strength = SET(strength);

    if ( _rate > 0 && { _strength > 0 } && { [player] call EFUNC(core,isExposed) } ) then {
        _rate = _rate * ([] call FUNC(getCalm));
        GVAR(irritation) = (GVAR(irritation) + _rate * _strength * TICK) min IRRITATION_MAX;
        if ( GVAR(irritation) >= GRIT_START ) then { GVAR(grit) = (GVAR(grit) + _rate * _strength * GRIT_RATE * TICK) min GRIT_MAX };
    } else {
        call _fnc_recover;
    };

    [] call FUNC(addDust);

    // while aiming the eyes stay open for a while. What was held back comes afterwards, also below SERIES_UPPER
    if ( GVAR(irritation) < SERIES_LOWER ) then { GVAR(delayed) = false };
    private _isDue = GVAR(irritation) >= SERIES_UPPER || GVAR(delayed);
    private _hold = _isDue && { [] call FUNC(canHold) };
    if ( _isDue && { [] call FUNC(isAiming) } ) then {
        GVAR(held) = (GVAR(held) + TICK) min HOLD_MAX;
        GVAR(delayed) = true;
    } else {
        if !( GVAR(delayed) || GVAR(series) ) then { GVAR(held) = (GVAR(held) - TICK) max 0 };
    };

    if ( !GVAR(series) && { _strength > 0 } && { isNil QGVAR(blink) } && { isNil QGVAR(keyLeft) } && { _isDue && !_hold } && { diag_tickTime >= GVAR(lastSeries) + MIN_PAUSE } ) then {
        [] call FUNC(startSeries);
    };
};

[[0, linearConversion [TEARS_START, IRRITATION_MAX, GVAR(irritation), 0, 1, true] * SET(strength)] select _canBlink] call FUNC(showTears);

// a blink draws the lids itself. In the gap of a double blink they stay half closed for the next one
if ( isNil QGVAR(blink) && { !(GVAR(series) && GVAR(fastBlink)) } ) then {
    [] call FUNC(updateWaver);
    [[0, [] call FUNC(getBlur)] select _canBlink, SQUINT_COMMIT] call FUNC(showBlur);
    [[0, [] call FUNC(getSquint)] select _canBlink, [] call FUNC(getDarkness), SQUINT_COMMIT] call FUNC(showLids);
};

if ( isNil QGVAR(slots) && { !SET(background) } && { GVAR(irritation) <= 0 } && { !GVAR(series) } && { isNil QGVAR(blink) } ) then {
    [] call FUNC(stopTick);
};
