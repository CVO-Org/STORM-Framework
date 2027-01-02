#include "..\script_component.hpp"

// degrees to each side of the wind, so the bands aren't all exactly parallel
#define ANGLE_MAX 4
// m/s, with less there is no wind that has a direction
#define CALM 0.01

/*
* Author: Zorn
* Client: starts a burst at a spot of the streamers: a particle source that stands still, so the streaks that fly off make a band.
*
* Notes:
* - The wind is read once, here. All streaks of a burst lie and fly along this axis, also when the wind turns during it. With one axis for
*   each streak the band would fan out.
* - The streaks get their direction and speed from storm_fx_blowing_fnc_alignSource, which has to follow in the same frame.
* - The client setting for the amount and a low frame rate count as for all other particles, see storm_core_particle_fnc_getInterval.
*
* Arguments:
* 0: Spot from the list, see storm_fx_blowing_fnc_findPlaces <ARRAY>
*
* Return Value:
* [source, class in CfgCloudlets, number of the last model, way]. The arguments of storm_fx_blowing_fnc_alignSource <ARRAY>
*
* Example:
* [_spot] call storm_fx_blowing_fnc_startBurst
*
* Public: No
*/

params ["_spot"];
_spot params ["_place", "_name", "_rise", "_normal", "_seconds"];

private _values = [_name] call FUNC(getValues);
// all spots together drop as many as a single source with this interval would
private _interval = ([_values get "interval", 1] call EFUNC(core_particle,getInterval)) * (_values get "spots");
([_place, _values, _interval, _interval] call FUNC(createSource)) params ["_source", "_cloudlet"];

private _speed = vectorMagnitude [wind select 0, wind select 1, 0];
private _angle = if ( _speed > CALM ) then { (wind select 0) atan2 (wind select 1) } else { 0 };
_angle = _angle - ANGLE_MAX + random (2 * ANGLE_MAX);
// along the ground, which rises by _rise per level metre
private _axis = [sin _angle, cos _angle, _rise];

[_source, _cloudlet, -1, [vectorNormalized _axis, _axis vectorMultiply _speed, _normal, _seconds]]
