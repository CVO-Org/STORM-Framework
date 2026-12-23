#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: creates a local particle source for each class.
*
* Arguments:
* 0: CfgCloudlets classes <ARRAY>
* 1: Position ASL <ARRAY>
*
* Return Value:
* Particle sources <ARRAY>
*
* Example:
* [["storm_sfx_debris_Dust"], getPosASL player] call storm_sfx_debris_fnc_createSources
*
* Public: No
*/

params ["_classes", "_position"];

_classes apply {
    private _source = "#particlesource" createVehicleLocal [0, 0, 0];
    _source setPosASL _position;
    _source setParticleClass _x;
    _source setDropInterval getNumber (configFile >> "CfgCloudlets" >> _x >> "interval");
    _source
}
