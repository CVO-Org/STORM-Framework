#include "..\script_component.hpp"

/*
* Author: Zorn
* Turns the next particles of a source along the wind, if their CfgCloudlets class has "storm_fx_particle_alongWind = 1". The game can only
* do that for particles of the type "SpaceObject", and only by script. Each call also tilts them a bit to one side and takes another
* model from "storm_fx_particle_shapes" than the call before, and the wind takes some along faster than others. The game can't animate the
* picture of such a particle, but see-through streaks that slide through each other change their look all the time. Everything else stays
* as in the class.
*
* Arguments:
* 0: Particle source <OBJECT>
* 1: Class in CfgCloudlets that the source already has <STRING>
* 2: Number of the model from the call before <NUMBER> (default: -1)
*
* Return Value:
* Number of the model, -1 if the class doesn't lie along the wind <NUMBER>
*
* Example:
* [_source, "storm_fx_particle_Snow_Band_Own"] call storm_fx_particle_fnc_alignSource
*
* Public: No
*/

params ["_source", "_cloudlet", ["_last", -1]];

private _config = configFile >> "CfgCloudlets" >> _cloudlet;
if ( getNumber (_config >> QGVAR(alongWind)) isNotEqualTo 1 ) exitWith { -1 };

// vectors in the class are {x, up, y}
private _fnc_vector = { getArray (_config >> _this) params ["_x1", "_up", "_y1"]; [_x1, _y1, _up] };
private _fnc_number = { getNumber (_config >> _this) };

// not all in exactly the same direction, and not all level: storm_fx_particle_fnc_moveSources calls this again and again
private _angle = windDir - 4 + random 8;
private _direction = [sin _angle, cos _angle, 0];
// more, and the edge of a streak just above the ground would be in it: the widest are 1 m to each side
private _roll = -4 + random 8;
private _up = [cos _angle * sin _roll, - sin _angle * sin _roll, cos _roll];

// never the same model twice in a row
private _shapes = getArray (_config >> QGVAR(shapes));
private _shape = floor random count _shapes;
if ( _shape isEqualTo _last ) then { _shape = (_shape + 1) mod count _shapes };

// from a third of the drag in the class up to all of it
private _rubbing = ("rubbing" call _fnc_number) * (0.33 + random 0.67);

// "" for the object: with objNull the game ignores the whole array and says nothing
_source setParticleParams [
    [_shapes select _shape, 1, 0, 1, 0], "", "SpaceObject",
    "timerPeriod" call _fnc_number, "lifeTime" call _fnc_number, "position" call _fnc_vector, "moveVelocity" call _fnc_vector,
    0, "weight" call _fnc_number, "volume" call _fnc_number, _rubbing,
    getArray (_config >> "size"), getArray (_config >> "color"), getArray (_config >> "animationSpeed"),
    "randomDirectionPeriod" call _fnc_number, "randomDirectionIntensity" call _fnc_number,
    "", "", "", 0, false, -1, getArray (_config >> "emissiveColor"),
    [_direction, _up]
];

_shape
