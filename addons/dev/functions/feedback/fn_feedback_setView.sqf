#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Puts the player at one of the places of fn_spots.sqf. The car and the helicopter only exist while the player uses that place.
*
* Arguments:
* 0: Index in storm_dev_feedback_spots <NUMBER>
*
* Return Value:
* None
*
* Example:
* [0] spawn storm_dev_fnc_feedback_setView;
*
* Public: No
*/

params ["_index"];

GVAR(feedback_viewIndex) = _index;
(GVAR(feedback_spots) select _index) params ["_key", "_position", "_dir", "", "_text"];

// scheduled: getting out takes a few frames
if ( !isNull objectParent player ) then {
    moveOut player;
    private _end = diag_tickTime + 3;
    waitUntil { isNull objectParent player || { diag_tickTime > _end } };
};
if ( !isNull GVAR(feedback_vehicle) ) then {
    deleteVehicleCrew GVAR(feedback_vehicle);
    deleteVehicle GVAR(feedback_vehicle);
};

switch ( _key ) do {
    case "car": {
        GVAR(feedback_vehicle) = createVehicle ["C_Offroad_01_F", _position, [], 0, "CAN_COLLIDE"];
        GVAR(feedback_vehicle) setDir _dir;
        GVAR(feedback_vehicle) setVectorUp surfaceNormal _position;
        GVAR(feedback_vehicle) allowDamage false;
        player moveInDriver GVAR(feedback_vehicle);
    };
    // The AI flies, so the hands are free for the rating. The player sits next to it and can take the controls (scroll menu)
    case "heli": {
        GVAR(feedback_vehicle) = createVehicle ["C_Heli_Light_01_civil_F", _position, [], 0, "FLY"];
        GVAR(feedback_vehicle) setDir _dir;
        GVAR(feedback_vehicle) setPosATL _position;
        GVAR(feedback_vehicle) setVelocity [0, 0, 0];
        GVAR(feedback_vehicle) allowDamage false;

        private _group = createGroup [civilian, true];
        private _pilot = _group createUnit ["C_man_pilot_F", _position, [], 0, "NONE"];
        _pilot moveInDriver GVAR(feedback_vehicle);
        _pilot allowDamage false;
        _pilot setBehaviour "CARELESS";
        GVAR(feedback_vehicle) flyInHeight [_position select 2, true];

        GVAR(feedback_vehicle) enableCopilot true;
        player moveInTurret [GVAR(feedback_vehicle), [0]];
    };
    default {
        player setPosATL _position;
        player setDir _dir;
        // out of a helicopter: not the pose of a fall
        player switchMove "";
    };
};
player setVelocity [0, 0, 0];

GVAR(feedback_status) set ["view", _text];
