#include "..\script_component.hpp"

// size of a crown in square metres (half width times half depth) that drops leaves at the interval of the preset
#define CROWN_REFERENCE 3.0625

// The game spreads the leaves in a box, but a crown is round: with this share of the width, the corners stay inside
#define ROUND 0.7

// seconds. A preset of a mission can have an interval of 0
#define INTERVAL_MIN 0.01

/*
* Author: Zorn
* Client: creates the local particle source in the crown of a tree. The leaves start anywhere in the crown.
*
* Arguments:
* 0: Tree <OBJECT>
* 1: Effect preset <STRING>
* 2: Intensity, already with the client setting <NUMBER>
* 3: Kind of plant, the entry of the preset with the cloudlet <STRING>
*
* Return Value:
* [[particle source, interval without the limit]], empty if there is nothing to drop <ARRAY>
*
* Example:
* [cursorObject, "storm_fx_leafabscission_Wind", 1, "leaves"] call storm_fx_leafabscission_fnc_createSources
*
* Public: No
*/

params ["_tree", "_name", "_intensity", "_kind"];

if ( _intensity <= 0 ) exitWith { [] };

private _values = [_name] call FUNC(getValues);
if ( count _values isEqualTo 0 ) exitWith { [] };

([_tree, _kind] call FUNC(getCrown)) params ["_center", "_size"];
_size params ["_halfX", "_halfY", "_halfZ"];

// a large crown drops more, a bush less
private _crownFactor = ((_halfX * _halfY) / CROWN_REFERENCE) max 0.3 min 2;

// the box of the game doesn't turn with the tree, so the narrow side counts
private _spread = (_halfX min _halfY) * ROUND;

// the game stops with a popup if setParticleClass gets an unknown class
private _cloudlet = _values getOrDefault [_kind, ""];
if ( _cloudlet isEqualTo "" ) exitWith { [] };
private _config = configFile >> "CfgCloudlets" >> _cloudlet;
if !( isClass _config ) exitWith {
    ERROR_2("Effect preset '%1': there is no class '%2' in CfgCloudlets of any loaded mod",_name,_cloudlet);
    []
};

private _source = "#particlesource" createVehicleLocal [0, 0, 0];
_source setPosASL _center;
_source setParticleClass _cloudlet;

// the class has its own random values, only the place comes from the crown. Config vectors are {x, up, y}
private _velocity = getArray (_config >> "moveVelocityVar");
_source setParticleRandom [
    getNumber (_config >> "lifeTimeVar"),
    [_spread, _spread, _halfZ],
    [_velocity param [0, 0], _velocity param [2, 0], _velocity param [1, 0]],
    getNumber (_config >> "rotationVelocityVar"),
    getNumber (_config >> "sizeVar"),
    getArray (_config >> "colorVar"),
    getNumber (_config >> "randomDirectionPeriodVar"),
    getNumber (_config >> "randomDirectionIntensityVar"),
    getNumber (_config >> "angleVar"),
    getNumber (_config >> "bounceOnSurfaceVar")
];

// storm_fx_leafabscission_fnc_limitDrops sets the real interval: it may stretch all of them to stay below MAX_DROPS.
// A particle source has no variables of its own, so the interval goes into the list
private _interval = (linearConversion [0, 1, _intensity, _values get "intervalmax", _values get "intervalmin", true] / _crownFactor) max INTERVAL_MIN;
_source setDropInterval _interval;

[[_source, _interval]]
