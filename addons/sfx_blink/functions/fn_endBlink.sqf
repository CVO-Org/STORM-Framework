#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: ends the running blink. A blink of a series takes a random amount off the eye irritation, then the series either
* ends (below SERIES_LOWER) or plans the next blink. An interrupted blink ends its series. The same for the blinks of the key.
*
* Arguments:
* 0: Interrupted: death, another unit, map, pause menu, Zeus <BOOL> (default: false)
*
* Return Value:
* None
*
* Example:
* [true] call storm_sfx_blink_fnc_endBlink
*
* Public: No
*/

params [ ["_interrupted", false] ];

if ( isNil QGVAR(blink) ) exitWith {};

private _blink = GVAR(blink);
GVAR(blink) = nil;
[_blink get "handle"] call CBA_fnc_removePerFrameHandler;
[[[] call FUNC(getBlur), 0] select _interrupted] call FUNC(showBlur);

private _double = (_blink get "double") && { !_interrupted };

// the lids stay where the blink left them: open, squinting, or half closed before the second blink of a double blink
private _squint = [0, [] call FUNC(getSquint)] select !_interrupted;
private _closure = [0, _blink get "until"] select _double;
private _darkness = if ( _squint > 0 ) then { linearConversion [0, 1, _closure, [] call FUNC(getDarkness), _blink get "darkness", true] } else { _blink get "darkness" };
[_squint + (1 - _squint) * _closure, _darkness] call FUNC(showLids);

// the irritation comes back slowly
if ( !isNil QGVAR(irritation) && { !_interrupted } ) then { GVAR(calmed) = [diag_tickTime, CALM_MIN + random (CALM_MAX - CALM_MIN)] };

private _series = _blink get "series";
// the key: there are more to come
if ( _series < 0 && { !isNil QGVAR(keyLeft) } ) exitWith {
    private _left = GVAR(keyLeft);
    GVAR(lastKey) = diag_tickTime;
    if ( _interrupted ) exitWith { GVAR(keyLeft) = nil };

    [KEY_RELIEF_MIN + random (KEY_RELIEF_MAX - KEY_RELIEF_MIN)] call FUNC(relieve);
    if ( _left <= 0 ) exitWith { GVAR(keyLeft) = nil };
    // real time, like the gaps of a series
    [{ diag_tickTime >= _this select 0 }, { [] call FUNC(nextKeyBlink) }, [diag_tickTime + KEY_GAP_MIN + random (KEY_GAP_MAX - KEY_GAP_MIN)]] call CBA_fnc_waitUntilAndExecute;
};
if ( _series < 0 || { isNil QGVAR(series) } || { !GVAR(series) } || { _series isNotEqualTo GVAR(seriesId) } ) exitWith {};

GVAR(lastBlinkEnd) = diag_tickTime;
if ( _interrupted ) exitWith { [] call FUNC(endSeries) };

[RELIEF_MIN + random (RELIEF_MAX - RELIEF_MIN)] call FUNC(relieve);
// with a lot of grit, more blinks wouldn't help
if ( GVAR(irritation) < SERIES_LOWER || { GVAR(irritation) <= GVAR(grit) } ) exitWith { [] call FUNC(endSeries) };

GVAR(fastBlink) = _double;
private _gap = [GAP_MIN + random (GAP_MAX - GAP_MIN), DOUBLE_GAP_MIN + random (DOUBLE_GAP_MAX - DOUBLE_GAP_MIN)] select _double;
// real time: with accelerated time the gaps stay as long
[{ diag_tickTime >= _this select 2 }, FUNC(nextBlink), [_series, [0, _blink get "until"] select _double, diag_tickTime + _gap]] call CBA_fnc_waitUntilAndExecute;
