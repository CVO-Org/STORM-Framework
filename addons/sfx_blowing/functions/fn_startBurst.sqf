#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: starts a burst at a spot: a particle source that stands still, so the wind draws a band of streaks. It drops streaks until it is
* deleted. Those in the air live on.
*
* Notes:
* - The streaks get their direction from storm_sfx_blowing_fnc_alignSource, which has to follow in the same frame.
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

[_source, _cloudlet, -1, [_rise, _normal, _seconds]]
