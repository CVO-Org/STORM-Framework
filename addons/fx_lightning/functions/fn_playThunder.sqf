#include "..\script_component.hpp"

// metres in which the thunder can be heard
#define HEARING_DISTANCE 3000

// A thunder further away than PROXY_START comes from a place in the direction of the strike, but closer: the game would
// hardly play a sound from 8 km. Its distance grows by PROXY_SCALE of the real one, so a further strike stays quieter.
// At 10 km the place is 2800 m away, still within HEARING_DISTANCE
#define PROXY_START 1000
#define PROXY_SCALE 0.2

// metres in which it shakes the camera
#define SHAKE_DISTANCE 150
#define SHAKE_POWER 8

// seconds after which the sound source and its helper are deleted in any case. A long rumble takes about a minute
#define SOUND_TIMEOUT 90

/*
* Author: Zorn
* Client: plays the thunder of a strike, at the moment it arrives. The distance at that moment chooses the sound.
*
* Arguments:
* 0: Position ASL <ARRAY>
* 1: Thunder near, in the middle and far away, classes in CfgSounds <ARRAY>
* 2: Pitch <NUMBER>
*
* Return Value:
* None
*
* Example:
* [getPosASL player, ["storm_sfx_lightning_ThunderNear01", "storm_sfx_lightning_ThunderMiddle01", "storm_sfx_lightning_ThunderFar01"], 1] call storm_sfx_lightning_fnc_playThunder
*
* Public: No
*/

params ["_position", "_thunder", "_pitch"];

private _camera = AGLToASL positionCameraToWorld [0, 0, 0];
private _distance = _camera vectorDistance _position;
if ( _distance < SHAKE_DISTANCE ) then {
    addCamShake [SHAKE_POWER * (1 - _distance / SHAKE_DISTANCE), 2, 20];
};

private _pool = 2;
if ( _distance <= THUNDER_MIDDLE ) then { _pool = 1 };
if ( _distance <= THUNDER_NEAR ) then { _pool = 0 };
private _sound = _thunder select _pool;

private _source = _position;
if ( _distance > PROXY_START ) then {
    private _proxy = PROXY_START + (_distance - PROXY_START) * PROXY_SCALE;
    _source = _camera vectorAdd ((_camera vectorFromTo _position) vectorMultiply _proxy);
};

private _helper = "Helper_Base_F" createVehicleLocal [0, 0, 0];
_helper setPosASL _source;

// without the speed of sound of the game, the delay is already over
private _say = _helper say3D [_sound, HEARING_DISTANCE, _pitch, 0, 0, false];

// the sound source can stay without its helper, so both go
private _fnc_delete = { params ["_helper", "_say"]; deleteVehicle _say; deleteVehicle _helper };
[{ isNull (_this select 1) }, _fnc_delete, [_helper, _say], SOUND_TIMEOUT, _fnc_delete] call CBA_fnc_waitUntilAndExecute;
