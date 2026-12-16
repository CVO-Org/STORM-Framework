#include "..\script_component.hpp"

// modes of the spectators in which the camera flies on its own
#define BIS_MODE_FREE "free"
#define ACE_MODE_FREE 0

/*
* Author: Zorn
* Returns the object that client effects follow: what the player sees the world from.
* Effects ask for it every time instead of using the player, so that other views can be added in one place.
*
* Notes:
* - Normally the player's unit or the vehicle it is in.
* - Zeus: the camera. While remote-controlling a unit, that unit or its vehicle. The same goes for a drone.
* - Spectator of the base game and of ACE: the free camera, otherwise the watched unit or its vehicle.
*
* Arguments:
* None
*
* Return Value:
* Object to take position and velocity from, objNull if there is none <OBJECT>
*
* Example:
* private _position = getPosASL ([] call storm_core_fnc_getFollowObject)
*
* Public: Yes
*/

private _camera = curatorCamera;

if ( isNull _camera && { missionNamespace getVariable ["BIS_EGSpectatorCamera_cameraMode", BIS_MODE_FREE] == BIS_MODE_FREE } ) then {
    _camera = missionNamespace getVariable ["BIS_EGSpectatorCamera_camera", objNull];
};

if ( isNull _camera && { missionNamespace getVariable ["ace_spectator_camMode", -1] isEqualTo ACE_MODE_FREE } ) then {
    _camera = missionNamespace getVariable ["ace_spectator_camera", objNull];
};

if ( !isNull _camera ) exitWith { _camera };

cameraOn
