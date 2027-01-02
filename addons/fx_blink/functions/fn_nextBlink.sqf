#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: the next blink of a series. Duration and depth are rolled for every blink: mostly the lids close fully,
* sometimes they only flutter. Some blinks are the first of a double blink: the lids only open partly, and the next one
* follows quickly. Never two double blinks in a row.
*
* Arguments:
* 0: Series the blink belongs to. A call of a series that has ended does nothing <NUMBER>
* 1: How far the lids are closed when the blink starts, 0..1 <NUMBER> (default: 0)
* 2: How long the eyes were kept open before, 0..1. The blink gets longer and closes fully <NUMBER> (default: 0)
*
* Return Value:
* None
*
* Example:
* [storm_sfx_blink_seriesId] call storm_sfx_blink_fnc_nextBlink
*
* Public: No
*/

params ["_id", ["_from", 0], ["_strain", 0]];

if ( isNil QGVAR(series) || { !GVAR(series) } || { _id isNotEqualTo GVAR(seriesId) } || { !isNil QGVAR(blink) } ) exitWith {};
if ( SET(strength) <= 0 || { !([] call FUNC(canBlink)) } ) exitWith { [] call FUNC(endSeries) };

// aiming: the rest of the series has to wait. Not in the middle of a double blink
if ( _strain <= 0 && { _from <= 0 } && { [] call FUNC(canHold) } ) exitWith {
    GVAR(delayed) = true;
    [] call FUNC(endSeries);
};

private _isHeavy = _from <= 0 && { random 1 < HEAVY_CHANCE };
private _double = !_isHeavy && { !GVAR(fastBlink) } && { random 1 < DOUBLE_CHANCE };
private _until = [0, DOUBLE_OPEN_MIN + random (DOUBLE_OPEN_MAX - DOUBLE_OPEN_MIN)] select _double;

private _depth = 1;
if ( _strain <= 0 && { !_isHeavy } && { random 1 < FLUTTER_CHANCE } ) then {
    _depth = FLUTTER_MIN + random (FLUTTER_MAX - FLUTTER_MIN);
};
// a blink always closes further than where it starts and where it stops
_depth = (_depth max (_from + 0.2) max (_until + 0.2)) min 1;

// the storm may have ended while the eyes are still irritated: then the look of the base class
private _preset = GETMGVAR(preset,createHashMap);
private _strength = SET(strength);

[
    BLINK_DURATION_MIN + random (BLINK_DURATION_MAX - BLINK_DURATION_MIN) + _strain * STRAIN_DURATION + ([0, HEAVY_DURATION] select _isHeavy),
    _depth,
    _from,
    _until,
    (_preset getOrDefault ["darkness", 0.8]) * _strength,
    (_preset getOrDefault ["blur", 1]) * _strength,
    _id,
    _double
] call FUNC(startBlink);
