#include "..\script_component.hpp"

// Seconds that one setFog lasts. It is set again after half of it, so it never ends: the engine would pick its own forecast then.
// Short ones are set again in every run, once per second. So the server can hang for about 3 seconds before one ends
#define STEP 15
#define STEP_MIN 4

// Seconds after the end of a transition in which the fog still glides to its target
#define LANDING 9

// m per second that the base altitude follows the players
#define ALTITUDE_SPEED 5

/*
* Author: Zorn
* Server: onUpdate of the effect "fog", once per second. Sets the next piece of the transition every few seconds, also while the
* storm holds. Otherwise the engine changes the fog as soon as a transition has ended.
*
* Arguments:
* 0: Slot ID <STRING>
* 1: Effect preset <STRING>
* 2: Intensity right now, 0..1 <NUMBER>
*
* Return Value:
* None
*
* Example:
* ["fog", "storm_fx_fog_Default", 0.5] call storm_fx_fog_fnc_update
*
* Public: No
*/

if ( CBA_missionTime < (GVAR(transition) get "nextSet") ) exitWith {};

private _remaining = (GVAR(transition) get "timeEnd") - CBA_missionTime;
private _arrived = _remaining <= -LANDING;
private _step = if ( _arrived ) then { STEP } else { _remaining max STEP_MIN min STEP };

// Near the end, each run covers a quarter of the way that is left. So the fog slows down and lands softly instead of jumping.
// What is missing now is about a tenth of a second of the transition, so nobody sees this
if ( _arrived && { !(GVAR(transition) get "arrived") } ) then {
    0 setFog ([] call FUNC(getFog));
    GVAR(transition) set ["arrived", true];
};

private _wait = if ( _step < 2 * STEP_MIN ) then { 0 } else { _step / 2 };

// also for a static preset: on a terrain with thin fog, its base can be above the players too
private _altitude = GVAR(transition) get "altitude";
private _players = [] call FUNC(getPlayerAltitude);

// not all at once, for example when most players are teleported
private _limit = ALTITUDE_SPEED * (_wait max 1);
if ( _players >= 0 ) then { GVAR(transition) set ["altitude", _altitude + ((_players - _altitude) max -_limit min _limit)] };

_step setFog ([CBA_missionTime + _step] call FUNC(getFog));
GVAR(transition) set ["nextSet", CBA_missionTime + _wait];
