#include "..\script_component.hpp"

// size of a crown in square metres (half width times half depth) that drops leaves at the interval of the preset
#define CROWN_REFERENCE 3.0625

// The game spreads the leaves in a box, but a crown is round: with this share of the width, the corners stay inside
#define ROUND 0.7

// seconds. A preset of a mission can have an interval of 0
#define INTERVAL_MIN 0.01

/*
* Author: Zorn
* Client: creates the local particle sources in the crown of a tree: one for the leaves, and one for the branches if the
* preset has them. The leaves start anywhere in the crown.
*
* Arguments:
* 0: Tree <OBJECT>
* 1: Effect preset <STRING>
* 2: Intensity, already with the client setting <NUMBER>
* 3: Kind of plant, the entry of the preset with the cloudlet <STRING>
*
* Return Value:
* [particle source, interval without the limit] for each, empty if there is nothing to drop <ARRAY>
*
* Example:
* [cursorObject, "storm_sfx_leaves_Breeze", 1, "leaves"] call storm_sfx_leaves_fnc_createSources
*
* Public: No
*/

params ["_tree", "_name", "_intensity", "_kind"];

if ( _intensity <= 0 ) exitWith { [] };

private _values = [_name] call FUNC(getValues);
if ( count _values isEqualTo 0 ) exitWith { [] };

([_tree] call FUNC(getCrown)) params ["_center", "_size"];
_size params ["_halfX", "_halfY", "_halfZ"];

// a large crown drops more, a bush less
private _crownFactor = ((_halfX * _halfY) / CROWN_REFERENCE) max 0.3 min 2;

// the box of the game doesn't turn with the tree, so the narrow side counts
private _spread = (_halfX min _halfY) * ROUND;

private _sources = [];
{
    _x params ["_cloudlet", "_min", "_max"];
    if ( _cloudlet isEqualTo "" ) then { continue };

    // the game stops with a popup if setParticleClass gets an unknown class
    private _config = configFile >> "CfgCloudlets" >> _cloudlet;
    if !( isClass _config ) then {
        ERROR_2("Effect preset '%1': there is no class '%2' in CfgCloudlets of any loaded mod",_name,_cloudlet);
        continue;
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

    // storm_sfx_leaves_fnc_clientTick sets the real interval: it may stretch all of them to stay below MAX_DROPS.
    // A particle source has no variables of its own, so the interval goes into the list
    private _interval = (linearConversion [0, 1, _intensity, _max, _min, true] / _crownFactor) max INTERVAL_MIN;
    _source setDropInterval _interval;
    _sources pushBack [_source, _interval];
} forEach [
    [_values getOrDefault [_kind, ""], _values get "intervalmin", _values get "intervalmax"],
    [_values get "branches", _values get "branchesintervalmin", _values get "branchesintervalmax"]
];

_sources
