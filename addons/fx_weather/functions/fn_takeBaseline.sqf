#include "..\script_component.hpp"

// seconds
#define KEEP_MIN 60
#define KEEP_MAX 3600

#define TOLERANCE 0.01

/*
* Author: Zorn
* Server: returns the weather from before the storm and stores it when a storm starts.
*
* Notes:
* - It stays the same for the whole storm.
* - It is used again if a new storm starts before the clouds are back. In singleplayer that takes up to an hour. Everything the
*   engine does on its own in that time, for example rain, comes from the clouds of the old storm and isn't the normal weather.
* - It isn't used again if overcast has left the way back, because then somebody else has changed the weather.
*
* Arguments:
* None
*
* Return Value:
* Values of storm_fx_weather_fnc_getCurrent and "temperature". "rainParams" is missing until a client has sent them to a dedicated server <HASHMAP>
*
* Example:
* [] call storm_fx_weather_fnc_takeBaseline
*
* Public: No
*/

private _keep = false;

if ( !isNil QGVAR(baseline) ) then {
    // a storm is running
    if ( !isNil QGVAR(transition) ) exitWith { _keep = true };

    GVAR(lastEnd) params ["_time", "_overcast"];
    private _since = CBA_missionTime - _time;
    private _target = GVAR(baseline) get "overcast";

    private _onTheWay = abs (overcast - _target) > TOLERANCE
        && { overcast > (_overcast min _target) - TOLERANCE }
        && { overcast < (_overcast max _target) + TOLERANCE };

    // the minute is for wind, which needs some seconds as well
    _keep = _since < KEEP_MIN || { _since < KEEP_MAX && _onTheWay };
};

if ( _keep ) exitWith { GVAR(baseline) };

GVAR(baseline) = [] call FUNC(getCurrent);

// STORM has its own shift in ACE, so without a storm it is always 0
GVAR(baseline) set ["temperature", 0];

if ( hasInterface ) then { GVAR(baseline) set ["rainParams", rainParams] };

GVAR(baseline)
