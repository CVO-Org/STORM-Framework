#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: creates the flames and the smoke of a fire. The light comes from storm_sfx_fires_fnc_updateLights. Everything is local, and
* none of it can harm anything.
*
* Arguments:
* 0: Position ASL <ARRAY>
* 1: FIRE_LOW, FIRE_HIGH, FIRE_TREE or FIRE_BUSH <NUMBER>
*
* Return Value:
* Particle sources <ARRAY>
*
* Example:
* [getPosASL player, 1] call storm_sfx_fires_fnc_createFire
*
* Public: No
*/

params ["_position", "_kind"];

private _classes = [
    [QGVAR(Flames_Low), QGVAR(Glow_Small), QGVAR(Embers)],
    [QGVAR(Flames), QGVAR(Glow), QGVAR(Smoke), QGVAR(Sparks), QGVAR(Embers)],
    [QGVAR(Flames_Tree), QGVAR(Glow_Small), QGVAR(Embers)],
    [QGVAR(Flames_Bush), QGVAR(Glow_Small), QGVAR(Embers)]
] select _kind;
_classes apply {
    private _source = "#particlesource" createVehicleLocal [0, 0, 0];
    _source setPosASL _position;
    _source setParticleClass _x;
    _source setDropInterval getNumber (configFile >> "CfgCloudlets" >> _x >> "interval");
    _source
}
