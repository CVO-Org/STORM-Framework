#include "..\script_component.hpp"

// metres in which the thunder can be heard
#define HEARING_DISTANCE 3000

// metres in which it shakes the camera
#define SHAKE_DISTANCE 150
#define SHAKE_POWER 8

// seconds after which the helper is deleted in any case. The longest thunder takes about 8
#define SOUND_TIMEOUT 30

/*
* Author: Zorn
* Client: plays the thunder of a strike, at the moment it arrives.
*
* Arguments:
* 0: Position ASL <ARRAY>
* 1: Class in CfgSounds <STRING>
*
* Return Value:
* None
*
* Example:
* [getPosASL player, "storm_sfx_lightning_Thunder1"] call storm_sfx_lightning_fnc_playThunder
*
* Public: No
*/

params ["_position", "_sound"];

private _distance = (AGLToASL positionCameraToWorld [0, 0, 0]) vectorDistance _position;
if ( _distance < SHAKE_DISTANCE ) then {
    addCamShake [SHAKE_POWER * (1 - _distance / SHAKE_DISTANCE), 2, 20];
};

private _helper = "Helper_Base_F" createVehicleLocal [0, 0, 0];
_helper setPosASL _position;

// without the speed of sound of the game, the delay is already over
private _source = _helper say3D [_sound, HEARING_DISTANCE, 1, 0, 0, false];

private _fnc_delete = { params ["_helper"]; deleteVehicle _helper };
[{ isNull (_this select 1) }, _fnc_delete, [_helper, _source], SOUND_TIMEOUT, _fnc_delete] call CBA_fnc_waitUntilAndExecute;
