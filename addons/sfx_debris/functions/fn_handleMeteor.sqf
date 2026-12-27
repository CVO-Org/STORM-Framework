#include "..\script_component.hpp"

// small ones: fewest, and how many more at most
#define SMALL_MIN 5
#define SMALL_MORE 3
// metres from the large one
#define DISTANCE_MIN 40
#define DISTANCE_MAX 250
// seconds in which the small ones start, and the start of the large one in between
#define DURATION 8
#define DELAY_LARGE 3

/*
* Author: Zorn
* Server: handles the request for a large meteor with small ones around it.
*
* Arguments:
* 0: Position, only the place on the map counts <ARRAY>
* 1: They do damage <BOOL>
*
* Return Value:
* None
*
* Example:
* [getPosASL player, false] call storm_sfx_debris_fnc_handleMeteor
*
* Public: No
*/

params ["_position", "_isDangerous"];

private _heading = GETMGVAR(heading,random 360);
private _fnc_ground = { [_this select 0, _this select 1, (getTerrainHeightASL _this) max 0] };
private _large = [QGVAR(Meteor_Large), QGVAR(Meteor_Large_Dangerous)] select _isDangerous;
private _small = [QGVAR(Meteors), QGVAR(Meteors_Dangerous)] select _isDangerous;

[FUNC(handleDrop), [_position call _fnc_ground, _large, _heading], DELAY_LARGE] call CBA_fnc_waitAndExecute;

for "_i" from 1 to (SMALL_MIN + floor random (SMALL_MORE + 1)) do {
    private _target = _position getPos [DISTANCE_MIN + random (DISTANCE_MAX - DISTANCE_MIN), random 360];
    [FUNC(handleDrop), [_target call _fnc_ground, _small, _heading], random DURATION] call CBA_fnc_waitAndExecute;
};
