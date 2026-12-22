#include "..\script_component.hpp"

// metres. Further away there is nothing to see or hear
#define VISIBLE_DISTANCE 10000
#define SPEED_OF_SOUND 343

// the same light as in the game's own strike
#define LIGHT_HEIGHT 10
#define LIGHT_FLASH 300

/*
* Author: Zorn
* Client: shows a strike: flash, bolt and later the thunder. Everything is local, and none of it can harm anything.
*
* Notes:
* - Rebuilds what BIS_fnc_moduleLightning shows. That function can't be used: its ammo "LightningBolt" always explodes, and it
*   turns off the lightning of the weather.
*
* Arguments:
* 0: Position ASL <ARRAY>
* 1: Class of the bolt <STRING>
* 2: Direction of the bolt <NUMBER>
* 3: Thunder near, in the middle and far away, classes in CfgSounds <ARRAY>
* 4: Pitch of the thunder <NUMBER>
*
* Return Value:
* None
*
* Example:
* [getPosASL player, "Lightning1_F", 0, ["storm_sfx_lightning_ThunderNear01", "storm_sfx_lightning_ThunderMiddle01", "storm_sfx_lightning_ThunderFar01"], 1] call storm_sfx_lightning_fnc_show
*
* Public: No
*/

if ( !hasInterface ) exitWith {};

params ["_position", "_bolt", "_direction", "_thunder", "_pitch"];

// the camera, so it is also right for Zeus and spectators
private _distance = (AGLToASL positionCameraToWorld [0, 0, 0]) vectorDistance _position;
if ( _distance > VISIBLE_DISTANCE ) exitWith {};

private _light = "#lightpoint" createVehicleLocal [0, 0, 0];
_light setPosASL (_position vectorAdd [0, 0, LIGHT_HEIGHT]);
_light setLightDayLight true;
_light setLightAmbient [0.05, 0.05, 0.1];
_light setLightColor [1, 1, 2];
_light setLightBrightness LIGHT_FLASH;

[FUNC(flicker), 0, [_light, _position, _bolt, _direction, diag_tickTime, objNull, 0]] call CBA_fnc_addPerFrameHandler;

[FUNC(playThunder), [_position, _thunder, _pitch], _distance / SPEED_OF_SOUND] call CBA_fnc_waitAndExecute;
