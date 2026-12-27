#include "..\script_component.hpp"

// aperture that the game chooses in daylight. Fire needs to be much brighter then, or it looks dull against the sky
#define DAYLIGHT 30

/*
* Author: Zorn
* Client: creates a local particle source for each class. By day it takes the class with "_Day" at the end, if there is one.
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

private _isDay = (apertureParams select 2) > DAYLIGHT;

_classes apply {
    private _class = [_x, _x + "_Day"] select (_isDay && { isClass (configFile >> "CfgCloudlets" >> _x + "_Day") });
    private _source = "#particlesource" createVehicleLocal [0, 0, 0];
    _source setPosASL _position;
    _source setParticleClass _class;
    _source setDropInterval getNumber (configFile >> "CfgCloudlets" >> _class >> "interval");
    _source
}
