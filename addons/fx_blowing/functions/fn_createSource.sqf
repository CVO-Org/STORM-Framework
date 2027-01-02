#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: creates a particle source that stands still at a spot and drops particles until it is deleted. Those in the air live on.
*
* Notes:
* - Which class is used at night is checked here, so at the start of each burst.
*
* Arguments:
* 0: Position ASL <ARRAY>
* 1: Values of the effect preset, "cloudlet" and "cloudletnight" are used <HASHMAP>
* 2: Seconds between two particles <NUMBER>
* 3: The same at night <NUMBER>
*
* Return Value:
* [source, class in CfgCloudlets, seconds between two particles] <ARRAY>
*
* Example:
* [_place, _values, 0.2, 0.2] call storm_sfx_blowing_fnc_createSource
*
* Public: No
*/

params ["_place", "_values", "_interval", "_intervalNight"];

private _cloudlet = _values get "cloudlet";
private _night = _values get "cloudletnight";
if ( sunOrMoon < 0.5 && { isClass (configFile >> "CfgCloudlets" >> _night) } ) then { _cloudlet = _night; _interval = _intervalNight };

private _source = "#particlesource" createVehicleLocal [0, 0, 0];
_source setParticleClass _cloudlet;
_source setPosASL _place;
_source setDropInterval _interval;

[_source, _cloudlet, _interval]
