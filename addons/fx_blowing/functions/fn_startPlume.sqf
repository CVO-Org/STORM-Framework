#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: starts a burst at a spot of the plumes: a particle source that stands still while the wind takes its particles along, so they make a
* long cloud that flies past in one piece.
*
* Notes:
* - The client setting for the amount and a low frame rate count as for all other particles, see storm_core_particle_fnc_getInterval.
*
* Arguments:
* 0: Spot from the list, see storm_fx_blowing_fnc_findPlaces <ARRAY>
*
* Return Value:
* [source, class in CfgCloudlets, seconds between two particles, the same right now]. For storm_fx_blowing_fnc_thinPlumes <ARRAY>
*
* Example:
* [_spot] call storm_fx_blowing_fnc_startPlume
*
* Public: No
*/

params ["_spot"];
_spot params ["_place", "_name", "_kind"];

private _values = [_name, _kind] call FUNC(getValues);
private _day = _values get "spotinterval";
private _night = _values get "spotintervalnight";
if ( _night <= 0 ) then { _night = _day };

([_day, _night] apply { [_x, 1] call EFUNC(core_particle,getInterval) }) params ["_interval", "_intervalNight"];
private _plume = [_place, _values, _interval, _intervalNight] call FUNC(createSource);
_plume + [_plume select 2]
