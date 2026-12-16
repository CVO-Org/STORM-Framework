#include "..\script_component.hpp"

// Seconds that one setFog lasts. It is set again after half of it, so it never ends: the engine would pick its own forecast then.
// This runs once per second, so the shortest one has to be a bit longer than two runs
#define STEP 15
#define STEP_MIN 4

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
* ["fog", "storm_fx_weather_fog_Dynamic_40", 0.5] call storm_fx_weather_fnc_fogUpdate
*
* Public: No
*/

if ( CBA_missionTime < (GVAR(fog) get "nextSet") ) exitWith {};

private _remaining = (GVAR(fog) get "timeEnd") - CBA_missionTime;
private _step = if ( _remaining > 0 ) then { _remaining max STEP_MIN min STEP } else { STEP };

// The last setFog of a transition took a bit longer than the transition. Only about a second of change is missing, so nobody sees this
if ( _remaining <= 0 && { !(GVAR(fog) get "arrived") } ) then {
    0 setFog ([] call FUNC(getFog));
    GVAR(fog) set ["arrived", true];
};

if ( GVAR(fog) get "dynamic" ) then {
    private _altitude = GVAR(fog) get "altitude";
    private _players = [] call FUNC(getPlayerAltitude);

    // not all at once, for example when most players are teleported
    private _limit = ALTITUDE_SPEED * _step / 2;
    if ( _players >= 0 ) then { GVAR(fog) set ["altitude", _altitude + ((_players - _altitude) max -_limit min _limit)] };
};

_step setFog ([CBA_missionTime + _step] call FUNC(getFog));
GVAR(fog) set ["nextSet", CBA_missionTime + _step / 2];
