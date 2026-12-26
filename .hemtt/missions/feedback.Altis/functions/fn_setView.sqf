/*
* Author: Zorn
* Puts the player at one of the places of fn_spots.sqf. The car and the helicopter only exist while the player uses that place.
*
* Arguments:
* 0: Index in feedback_spots <NUMBER>
*
* Return Value:
* None
*
* Example:
* [0] spawn feedback_fnc_setView;
*
* Public: No
*/

params ["_index"];

feedback_viewIndex = _index;
(feedback_spots select _index) params ["_key", "_position", "_dir"];

// scheduled: getting out takes a few frames
if ( !isNull objectParent player ) then {
    moveOut player;
    private _end = diag_tickTime + 3;
    waitUntil { isNull objectParent player || { diag_tickTime > _end } };
};
if ( !isNull feedback_vehicle ) then {
    deleteVehicleCrew feedback_vehicle;
    deleteVehicle feedback_vehicle;
};

switch ( _key ) do {
    case "car": {
        feedback_vehicle = createVehicle ["C_Offroad_01_F", _position, [], 0, "CAN_COLLIDE"];
        feedback_vehicle setDir _dir;
        feedback_vehicle setVectorUp surfaceNormal _position;
        feedback_vehicle allowDamage false;
        player moveInDriver feedback_vehicle;
    };
    // The AI flies, so the hands are free for the rating. The player sits next to it and can take the controls (scroll menu)
    case "heli": {
        feedback_vehicle = createVehicle ["C_Heli_Light_01_civil_F", _position, [], 0, "FLY"];
        feedback_vehicle setDir _dir;
        feedback_vehicle setPosATL _position;
        feedback_vehicle setVelocity [0, 0, 0];
        feedback_vehicle allowDamage false;

        private _group = createGroup [civilian, true];
        private _pilot = _group createUnit ["C_man_pilot_F", _position, [], 0, "NONE"];
        _pilot moveInDriver feedback_vehicle;
        _pilot allowDamage false;
        _pilot setBehaviour "CARELESS";
        feedback_vehicle flyInHeight [_position select 2, true];

        feedback_vehicle enableCopilot true;
        player moveInTurret [feedback_vehicle, [0]];
    };
    default {
        player setPosATL _position;
        player setDir _dir;
        // out of a helicopter: not the pose of a fall
        player switchMove "";
    };
};
player setVelocity [0, 0, 0];

feedback_status set ["view", localize ("STR_feedback_view_" + _key)];
