#include "..\script_component.hpp"

// metres from the camera. Such a small fire can't be seen further away
#define VISIBLE_DISTANCE 1500

// most fires at once, the oldest one makes room
#define FIRE_LIMIT 12

// share of the time after which the flames are gone, embers and smoke stay to the end
#define FLAME_SHARE 0.6

// metres below the strike in which the crown of a tree glows
#define CROWN_DEPTH 1.5

#define LIGHT_BRIGHTNESS 0.35

/*
* Author: Zorn
* Client: lets the place of a strike burn for a while: flames on the ground, only embers and smoke in a tree. Everything is local,
* and none of it can harm anything.
*
* Notes:
* - storm_sfx_lightning_fires holds [light, particle sources] of every fire. It only exists while something burns.
* - Nothing burns on the ground while it snows.
* - A fire goes on when the storm ends, it is out after its time.
*
* Arguments:
* 0: Position ASL <ARRAY>
* 1: FIRE_GROUND or FIRE_TREE <NUMBER>
* 2: Seconds <NUMBER>
*
* Return Value:
* None
*
* Example:
* [getPosASL player, 1, 45] call storm_sfx_lightning_fnc_burn
*
* Public: No
*/

params ["_position", "_kind", "_seconds"];

if ( !hasInterface || { _kind isEqualTo FIRE_NONE } ) exitWith {};
if ( (AGLToASL positionCameraToWorld [0, 0, 0]) vectorDistance _position > VISIBLE_DISTANCE ) exitWith {};

private _isGround = _kind isEqualTo FIRE_GROUND;
// here and not on the server: rainParams is empty on a dedicated one
if ( _isGround && { rain > 0 } && { rainParams param [15, false] } ) exitWith {};
if ( !_isGround ) then { _position = _position vectorDiff [0, 0, CROWN_DEPTH] };

private _light = "#lightpoint" createVehicleLocal [0, 0, 0];
_light setPosASL (_position vectorAdd [0, 0, 0.5]);
_light setLightColor [1, 0.4, 0.1];
_light setLightAmbient [0.3, 0.12, 0.03];
_light setLightBrightness ([LIGHT_BRIGHTNESS / 3, LIGHT_BRIGHTNESS] select _isGround);

// the flames are the last one, see storm_sfx_lightning_fnc_extinguish
private _classes = [QGVAR(Embers), QGVAR(Smoke)];
if ( _isGround ) then { _classes pushBack QGVAR(Flames) };
private _sources = _classes apply {
    private _source = "#particlesource" createVehicleLocal [0, 0, 0];
    _source setPosASL _position;
    _source setParticleClass _x;
    _source setDropInterval getNumber (configFile >> "CfgCloudlets" >> _x >> "interval");
    _source
};

if ( isNil QGVAR(fires) ) then { GVAR(fires) = [] };
if ( count GVAR(fires) >= FIRE_LIMIT ) then { [GVAR(fires) select 0 select 0, true] call FUNC(extinguish) };
GVAR(fires) pushBack [_light, _sources];

[FUNC(extinguish), [_light, false], _seconds * FLAME_SHARE] call CBA_fnc_waitAndExecute;
[FUNC(extinguish), [_light, true], _seconds] call CBA_fnc_waitAndExecute;
