#include "..\script_component.hpp"

// a streak is at most this part faster or slower than the wind. Much more, and the band would tear apart
#define SPEED_SPREAD 0.07

/*
* Author: Zorn
* Client: the next streaks of a source lie along the axis of the burst and fly along it. The game can only turn particles of the type
* "SpaceObject", and only by script. Each call also tilts them a bit to one side, takes another model from "storm_sfx_blowing_shapes" of the
* class than the call before, and makes them a bit faster or slower. The game can't animate the picture of such a particle, but see-through
* streaks that slide through each other change their look all the time. Everything else stays as in the class.
* The wind doesn't move a streak in flight (rubbing = 0 in the class). Otherwise it would lie across its way as soon as the wind turns.
*
* Arguments:
* 0: Particle source <OBJECT>
* 1: Class in CfgCloudlets that the source already has <STRING>
* 2: Number of the model from the call before, -1 for none <NUMBER>
* 3: The way: [direction with a length of 1, velocity in m/s, upright vector of the ground, seconds until something is in it at this
*    velocity], see storm_sfx_blowing_fnc_startBurst <ARRAY>
*
* Return Value:
* Number of the model <NUMBER>
*
* Example:
* [_source, "storm_sfx_blowing_SnowStreamers", -1, [[0, 1, 0], [0, 10, 0], [0, 0, 1], 5]] call storm_sfx_blowing_fnc_alignSource
*
* Public: No
*/

params ["_source", "_cloudlet", "_last", "_way"];
_way params ["_direction", "_velocity", "_normal", "_seconds"];

private _config = configFile >> "CfgCloudlets" >> _cloudlet;

// vectors in the class are {x, up, y}
private _fnc_vector = { getArray (_config >> _this) params ["_x1", "_up", "_y1"]; [_x1, _y1, _up] };
private _fnc_number = { getNumber (_config >> _this) };

// Not all level: this runs again and again during a burst. More, and the edge of a streak just above the ground would be in it: the widest
// are 1 m to each side
private _roll = -4 + random 8;
// to the right, level, and how much the ground rises on the way there
private _right = vectorNormalized [_direction select 1, - (_direction select 0), 0];
private _aside = - (_normal vectorDotProduct _right) / ((_normal select 2) max 0.1);
private _up = vectorNormalized ((_right vectorAdd [0, 0, _aside + tan _roll]) vectorCrossProduct _direction);

// never the same model twice in a row
private _shapes = getArray (_config >> QGVAR(shapes));
private _shape = floor random count _shapes;
if ( _shape isEqualTo _last ) then { _shape = (_shape + 1) mod count _shapes };

// the whole velocity, so a streak stays on the axis and at its height above a slope
private _factor = 1 - SPEED_SPREAD + random (2 * SPEED_SPREAD);
// a faster one is at the obstacle earlier. And some live longer than others
private _lifeTime = ("lifeTime" call _fnc_number) min ((_seconds / _factor - ("lifeTimeVar" call _fnc_number)) max 1);

// "" for the object: with objNull the game ignores the whole array and says nothing
_source setParticleParams [
    [_shapes select _shape, 1, 0, 1, 0], "", "SpaceObject",
    "timerPeriod" call _fnc_number, _lifeTime, "position" call _fnc_vector, _velocity vectorMultiply _factor,
    0, "weight" call _fnc_number, "volume" call _fnc_number, "rubbing" call _fnc_number,
    getArray (_config >> "size"), getArray (_config >> "color"), getArray (_config >> "animationSpeed"),
    "randomDirectionPeriod" call _fnc_number, "randomDirectionIntensity" call _fnc_number,
    "", "", "", 0, false, -1, getArray (_config >> "emissiveColor"),
    [_direction, _up]
];

_shape
