#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: creates the light of a fire, still dark. storm_sfx_fires_fnc_updateLights makes it brighter and lets it flicker.
*
* Arguments:
* 0: Position ASL <ARRAY>
* 1: FIRE_LOW, FIRE_HIGH, FIRE_TREE or FIRE_BUSH <NUMBER>
*
* Return Value:
* Light <OBJECT>
*
* Example:
* [getPosASL player, 1] call storm_sfx_fires_fnc_createLight
*
* Public: No
*/

params ["_position", "_kind"];

// above the flames, so it reaches far over the ground
private _light = "#lightpoint" createVehicleLocal [0, 0, 0];
_light setPosASL (_position vectorAdd [0, 0, [2, 5, 1, 2] select _kind]);
_light setLightColor [1, 0.38, 0.08];
_light setLightAmbient [0.35, 0.12, 0.02];
_light setLightDayLight true;
// start, constant, linear, quadratic, where it begins to end, and where it ends. Very bright at the fire, then it drops fast, but
// a weak rest reaches further: that is the linear part, a quadratic one would swallow the rest
_light setLightAttenuation ([[0, 0.1, 0.6, 0.02, 30, 70], [0, 0.1, 0.6, 0.01, 50, 120]] select (_kind isEqualTo FIRE_HIGH));
_light setLightIntensity 0;
_light
