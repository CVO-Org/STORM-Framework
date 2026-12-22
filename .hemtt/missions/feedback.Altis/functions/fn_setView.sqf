/*
* Author: Zorn
* Puts the player at one of the places of fn_spots.sqf. The car only exists while the player uses that place.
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
if ( !isNull feedback_car ) then { deleteVehicle feedback_car };

if ( _key isEqualTo "car" ) then {
    feedback_car = createVehicle ["C_Offroad_01_F", _position, [], 0, "CAN_COLLIDE"];
    feedback_car setDir _dir;
    feedback_car allowDamage false;
    player moveInDriver feedback_car;
} else {
    player setPosATL _position;
    player setDir _dir;
};
player setVelocity [0, 0, 0];

feedback_status set ["view", localize ("STR_feedback_view_" + _key)];
