#include "..\script_component.hpp"

/*
* Author: Zorn
* Tells if a burst blows at a spot of one of the two effects right now, and which one. It comes from the time of the mission and the position of the spot, so it
* is the same on every machine without a message, and not all spots blow at once.
*
* Arguments:
* 0: Spot from the list, see storm_sfx_blowing_fnc_findPlaces <ARRAY>
* 1: Time <NUMBER> (default: CBA_missionTime)
*
* Return Value:
* Number of the burst, one higher for the next one. -1 in the pause between two bursts <NUMBER>
*
* Example:
* [_spot] call storm_sfx_blowing_fnc_getBurst
*
* Public: No
*/

params ["_spot", ["_time", CBA_missionTime]];
_spot params ["_place", "_name"];

private _values = [_name] call FUNC(getValues);
if ( count _values isEqualTo 0 ) exitWith { -1 };
private _burstTime = _values get "bursttime";
private _period = _burstTime + (_values get "pausetime");

// never below 0, also outside of the map
private _clock = _time + abs (_place select 0) + abs (_place select 1);
if ( _clock mod _period >= _burstTime ) exitWith { -1 };
floor (_clock / _period)
