#include "..\script_component.hpp"

// degrees to each side of the wind, so the bands aren't all exactly parallel
#define ANGLE_MAX 4
// m/s, with less there is no wind that has a direction
#define CALM 0.01

/*
* Author: Zorn
* Client: starts a burst at a spot: a particle source that stands still, so the streaks that fly off make a band. It drops streaks until it
* is deleted. Those in the air live on.
*
* Notes:
* - The wind is read once, here. All streaks of a burst lie and fly along this axis, also when the wind turns during it. With one axis for
*   each streak the band would fan out.
* - The streaks get their direction and speed from storm_sfx_blowing_fnc_alignSource, which has to follow in the same frame.
* - The client setting for the amount and a low frame rate count as for all other particles, see storm_fx_particle_fnc_getInterval.
* - Which classes are used at night is checked at the start of each burst.
*
* Arguments:
* 0: Spot from the list, see storm_sfx_blowing_fnc_findPlaces <ARRAY>
*
* Return Value:
* [source, class in CfgCloudlets, number of the last model, way]. The arguments of storm_sfx_blowing_fnc_alignSource <ARRAY>
*
* Example:
* [_spot] call storm_sfx_blowing_fnc_startBurst
*
* Public: No
*/

params ["_spot"];
_spot params ["_place", "_name", "_rise", "_normal", "_seconds"];

private _values = [_name] call FUNC(getValues);
private _cloudlet = _values get "cloudlet";
private _night = _values get "cloudletnight";
if ( sunOrMoon < 0.5 && { isClass (configFile >> "CfgCloudlets" >> _night) } ) then { _cloudlet = _night };

private _source = "#particlesource" createVehicleLocal [0, 0, 0];
_source setParticleClass _cloudlet;
_source setPosASL _place;
// all spots together drop as many as a single source with this interval would
_source setDropInterval (([_values get "interval", 1] call EFUNC(fx_particle,getInterval)) * (_values get "spots"));

private _speed = vectorMagnitude [wind select 0, wind select 1, 0];
private _angle = if ( _speed > CALM ) then { (wind select 0) atan2 (wind select 1) } else { 0 };
_angle = _angle - ANGLE_MAX + random (2 * ANGLE_MAX);
// along the ground, which rises by _rise per level metre
private _axis = [sin _angle, cos _angle, _rise];

[_source, _cloudlet, -1, [vectorNormalized _axis, _axis vectorMultiply _speed, _normal, _seconds]]
