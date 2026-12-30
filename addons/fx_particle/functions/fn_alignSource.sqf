#include "..\script_component.hpp"

// how strongly the air drags a particle, m/s² = DRAG * rubbing / weight * (speed against the air)². Measured in the game, 2026-12-30
#define DRAG 0.6
// a particle with this weight and a volume of 1 floats, a lighter one rises
#define AIR 1.275
// the weight can't change by more, or a rising streak would have none left
#define MAX_WEIGHT_CHANGE 1
// metres per metre, below that the ground is flat
#define FLAT 0.005

/*
* Author: Zorn
* Turns the next particles of a source along the wind, if their CfgCloudlets class has "storm_fx_particle_alongWind = 1". The game can only
* do that for particles of the type "SpaceObject", and only by script. Each call also tilts them a bit to one side and takes another
* model from "storm_fx_particle_shapes" than the call before, and the wind takes some along faster than others. The game can't animate the
* picture of such a particle, but see-through streaks that slide through each other change their look all the time. Everything else stays
* as in the class.
* On a slope the streak lies parallel to the ground and flies along it. It starts with the speed of the wind, and its weight keeps it at the
* height: a lighter one rises, a heavier one sinks, and the drag of the air keeps that speed even.
*
* Arguments:
* 0: Particle source <OBJECT>
* 1: Class in CfgCloudlets that the source already has <STRING>
* 2: Number of the model from the call before <NUMBER> (default: -1)
* 3: The way: [metres it rises per metre, upright vector of the ground, seconds until something is in it] <ARRAY> (default: flat)
*
* Return Value:
* Number of the model, -1 if the class doesn't lie along the wind <NUMBER>
*
* Example:
* [_source, "storm_fx_particle_SnowBands"] call storm_fx_particle_fnc_alignSource
*
* Public: No
*/

params ["_source", "_cloudlet", ["_last", -1], ["_way", []]];
_way params [["_rise", 0], ["_normal", [0, 0, 1]], ["_seconds", -1]];

private _config = configFile >> "CfgCloudlets" >> _cloudlet;
if ( getNumber (_config >> QGVAR(alongWind)) isNotEqualTo 1 ) exitWith { -1 };

// vectors in the class are {x, up, y}
private _fnc_vector = { getArray (_config >> _this) params ["_x1", "_up", "_y1"]; [_x1, _y1, _up] };
private _fnc_number = { getNumber (_config >> _this) };

// not all in exactly the same direction, and not all level: storm_fx_particle_fnc_moveSources calls this again and again
private _angle = windDir - 4 + random 8;
private _direction = vectorNormalized [sin _angle, cos _angle, _rise];
// more, and the edge of a streak just above the ground would be in it: the widest are 1 m to each side
private _roll = -4 + random 8;
private _aside = - ((_normal select 0) * cos _angle - (_normal select 1) * sin _angle) / ((_normal select 2) max 0.1);
private _up = vectorNormalized ([cos _angle, - sin _angle, _aside + tan _roll] vectorCrossProduct _direction);

// never the same model twice in a row
private _shapes = getArray (_config >> QGVAR(shapes));
private _shape = floor random count _shapes;
if ( _shape isEqualTo _last ) then { _shape = (_shape + 1) mod count _shapes };

// from a third of the drag in the class up to all of it
private _rubbing = ("rubbing" call _fnc_number) * (0.33 + random 0.67);
private _weight = "weight" call _fnc_number;
private _velocity = "moveVelocity" call _fnc_vector;
private _lifeTime = "lifeTime" call _fnc_number;
// some live longer than others
if ( _seconds > 0 ) then { _lifeTime = _lifeTime min ((_seconds - ("lifeTimeVar" call _fnc_number)) max 1) };

if ( abs _rise > FLAT ) then {
    private _climb = _rise * vectorMagnitude wind;
    _rubbing = _rubbing min (MAX_WEIGHT_CHANGE * GRAVITY / (DRAG * _climb ^ 2));
    _weight = AIR - DRAG * _rubbing * _climb * abs _climb / GRAVITY;
    _velocity = wind vectorAdd [0, 0, _climb];
};

// "" for the object: with objNull the game ignores the whole array and says nothing
_source setParticleParams [
    [_shapes select _shape, 1, 0, 1, 0], "", "SpaceObject",
    "timerPeriod" call _fnc_number, _lifeTime, "position" call _fnc_vector, _velocity,
    0, _weight, "volume" call _fnc_number, _rubbing,
    getArray (_config >> "size"), getArray (_config >> "color"), getArray (_config >> "animationSpeed"),
    "randomDirectionPeriod" call _fnc_number, "randomDirectionIntensity" call _fnc_number,
    "", "", "", 0, false, -1, getArray (_config >> "emissiveColor"),
    [_direction, _up]
];

_shape
