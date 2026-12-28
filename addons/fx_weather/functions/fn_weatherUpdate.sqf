#include "..\script_component.hpp"

// the forecast shows the target of overcast
#define TOLERANCE 0.01
// seconds that the switch of the rain parameters waits for the answer of a client
#define ANSWER_TIME 3

/*
* Author: Zorn
* Server: onUpdate of the effect "weather", once per second. Sets every value again, also while the storm holds: the engine changes
* them on its own, above all it starts rain whenever overcast is above 0.5.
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
* ["weather", "storm_fx_weather_SnowStorm", 0.5] call storm_fx_weather_fnc_weatherUpdate
*
* Public: No
*/

private _target = GVAR(transition) get "target";
private _timeStart = GVAR(transition) get "timeStart";
private _timeEnd = GVAR(transition) get "timeEnd";
private _remaining = (_timeEnd - CBA_missionTime) max 0;

// up to the next run
private _step = _remaining min 1;

{
    if ( _x isEqualTo "overcast" ) then {
        // Only if the engine has picked another target. Every call starts the hour in singleplayer again
        if ( abs (overcastForecast - _y) > TOLERANCE ) then { _remaining setOvercast _y };
        continue
    };

    // holds on its own. The wind is set every frame in storm_fx_weather_fnc_windLoop
    if ( _x in ["temperature", "wind"] ) then { continue };

    [_x, [_x, CBA_missionTime + _step] call FUNC(getValue), _step] call FUNC(setValue);
} forEach _target;

if ( "temperature" in _target ) then { [] call FUNC(updateTemperature) };

private _rainParams = GVAR(transition) get "rainParams";
private _activeParams = GVAR(transition) get "activeParams";

// As long as the clients still have the parameters from before the storm. With a short transition, the switch would be faster than
// the answer, and the parameters of the mission would be lost
private _isWaiting = false;
if ( _activeParams isEqualTo "" && { !("rainParams" in GVAR(baseline)) } ) then {
    private _players = allPlayers - entities "HeadlessClient_F";
    if ( _players isEqualTo [] ) exitWith {};
    [QGVAR(askRainParams), [], _players select 0] call CBA_fnc_targetEvent;
    _isWaiting = CBA_missionTime < _timeStart + ANSWER_TIME;
};

if ( _rainParams isNotEqualTo _activeParams && { !_isWaiting && { CBA_missionTime >= (_timeStart + _timeEnd) / 2 } } ) then {
    [_rainParams] call FUNC(switchRainParams);
};
