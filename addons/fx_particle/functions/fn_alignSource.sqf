#include "..\script_component.hpp"

/*
* Author: Zorn
* Turns new particles of a source along the wind, if their CfgCloudlets class has "storm_fx_particle_alongWind = 1". The game can only do
* that for particles of the type "SpaceObject", and only by script. Everything else stays as in the class.
*
* Arguments:
* 0: Particle source <OBJECT>
* 1: Class in CfgCloudlets that the source already has <STRING>
*
* Return Value:
* None
*
* Example:
* [_source, "storm_fx_particle_Snow_Band_Own"] call storm_fx_particle_fnc_alignSource
*
* Public: No
*/

params ["_source", "_cloudlet"];

private _config = configFile >> "CfgCloudlets" >> _cloudlet;
if ( getNumber (_config >> QGVAR(alongWind)) isNotEqualTo 1 ) exitWith {};

// vectors in the class are {x, up, y}
private _fnc_vector = { getArray (_config >> _this) params ["_x1", "_up", "_y1"]; [_x1, _y1, _up] };
private _fnc_number = { getNumber (_config >> _this) };

// not all in exactly the same direction: storm_fx_particle_fnc_update calls this again and again
private _angle = windDir - 4 + random 8;
private _direction = [sin _angle, cos _angle, 0];

// "" for the object: with objNull the game ignores the whole array and says nothing
_source setParticleParams [
    [getText (_config >> "particleShape"), 1, 0, 1, 0], "", "SpaceObject",
    "timerPeriod" call _fnc_number, "lifeTime" call _fnc_number, "position" call _fnc_vector, "moveVelocity" call _fnc_vector,
    0, "weight" call _fnc_number, "volume" call _fnc_number, "rubbing" call _fnc_number,
    getArray (_config >> "size"), getArray (_config >> "color"), getArray (_config >> "animationSpeed"),
    "randomDirectionPeriod" call _fnc_number, "randomDirectionIntensity" call _fnc_number,
    "", "", "", 0, false, -1, getArray (_config >> "emissiveColor"),
    [_direction, [0, 0, 1]]
];
