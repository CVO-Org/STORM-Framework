#include "..\script_component.hpp"

#define SCORCH "a3\structures_f_oldman\decals\decal_scorchmark_01_small_f.p3d"
#define CRATER "a3\structures_f_enoch\military\training\shellcrater_02_small_f.p3d"

// most marks at once, the oldest one makes room
#define MARK_LIMIT 60

// metres above the terrain up to which an impact has hit the ground, and not a roof or a tree
#define GROUND_HEIGHT 0.5

/*
* Author: Zorn
* Client: leaves a mark on the ground for a while, where a lightning or a rock came down. Everything is local.
*
* Notes:
* - The direction comes from the position, so all players see the same mark without sending it.
* - Nothing on water, roofs and in trees. On a road there is a burnt spot instead of a crater.
* - storm_core_marks holds the objects, the oldest first. It only exists while there is one. A mark stays after the storm.
*
* Arguments:
* 0: Position ASL <ARRAY>
* 1: Metres across <NUMBER>
* 2: Seconds until it disappears, 0 for no mark <NUMBER>
* 3: A crater instead of a burnt spot <BOOL> (default: false)
*
* Return Value:
* The mark, objNull if there is none <OBJECT>
*
* Example:
* [getPosASL player, 2, 600] call storm_core_fnc_placeMark
*
* Public: No
*/

params ["_position", "_size", "_seconds", ["_isCrater", false]];

if ( !hasInterface || { _seconds <= 0 } ) exitWith { objNull };

private _ground = getTerrainHeightASL _position;
if ( _ground <= 0 || { abs ((_position select 2) - _ground) > GROUND_HEIGHT } ) exitWith { objNull };

if ( _isCrater && { isOnRoad ASLToAGL _position } ) then { _isCrater = false };

_position = [_position select 0, _position select 1, _ground];
private _model = [SCORCH, CRATER] select _isCrater;
private _mark = createSimpleObject [_model, _position, true];
if ( isNull _mark ) exitWith { WARNING_1("The model '%1' can't be created",_model); objNull };

// only for the eyes: it must not lift a player or stop a car
_mark setPhysicsCollisionFlag false;

(0 boundingBoxReal _mark) params ["_corner", "_opposite"];
(_opposite vectorDiff _corner) params ["_width", "_length"];

private _angle = ((_position select 0) * 7 + (_position select 1) * 13) % 360;
private _up = surfaceNormal _position;
private _side = vectorNormalized ([sin _angle, cos _angle, 0] vectorCrossProduct _up);
_mark setVectorDirAndUp [_up vectorCrossProduct _side, _up];
_mark setPosASL _position;
// last, because a new direction resets the scale
_mark setObjectScale (_size / ((_width max _length) max 0.1));

if ( isNil QGVAR(marks) ) then { GVAR(marks) = [] };
if ( count GVAR(marks) >= MARK_LIMIT ) then { deleteVehicle (GVAR(marks) deleteAt 0) };
GVAR(marks) pushBack _mark;

[{
    params ["_mark"];
    // the limit or storm_core_fnc_clearMarks was faster
    private _index = GETMGVAR(marks,[]) find _mark;
    if ( isNull _mark || { _index < 0 } ) exitWith {};
    deleteVehicle _mark;
    GVAR(marks) deleteAt _index;
    if ( GVAR(marks) isEqualTo [] ) then { GVAR(marks) = nil };
}, [_mark], _seconds] call CBA_fnc_waitAndExecute;

_mark
