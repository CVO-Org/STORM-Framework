#include "..\script_component.hpp"

#define SCORCH "a3\structures_f_oldman\decals\decal_scorchmark_01_small_f.p3d"
#define CRATER "a3\structures_f_enoch\military\training\shellcrater_01_f.p3d"

// share of the part below its middle that a crater is raised by. At 0 the ground hides its pit, at 1 it looks like a hill
#define CRATER_LIFT 0.4

// A crater is never wider, in metres. Its model has a roadway LOD, which stays solid without collision: one walks over its rim.
// Measured in the autotest: 0.08 m high at 2.4 m, 0.18 m at 3.6 m
#define CRATER_MAX 2.4

// most marks at once, the oldest one makes room
#define MARK_LIMIT 60

// metres above the terrain up to which an impact has hit the ground, and not a roof or a tree
#define GROUND_HEIGHT 0.5

// metres across. Below, less grass disappears
#define SMALL_SIZE 1.5

/*
* Author: Zorn
* Client: leaves a mark on the ground for a while, where a lightning or a rock came down. Everything is local.
*
* Notes:
* - The direction comes from the position, so all players see the same mark without sending it.
* - A crater that should be wider than it can be lies in a burnt spot of the full size.
* - Nothing on water, roofs and in trees. On a road there is a burnt spot instead of a crater.
* - The grass on it is gone as long as the mark is there, otherwise it would hide the mark.
* - storm_core_marks holds [mark, object that removes the grass] for each, the oldest first. It only exists while there is one. A mark stays after the storm.
*
* Arguments:
* 0: Position ASL <ARRAY>
* 1: Metres across, a crater has at most 2.4 <NUMBER>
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

private _isRoad = isOnRoad ASLToAGL _position;
if ( _isRoad ) then { _isCrater = false };
if ( _isCrater && { _size > CRATER_MAX } ) then {
    [_position, _size, _seconds] call FUNC(placeMark);
    _size = CRATER_MAX;
};

_position = [_position select 0, _position select 1, _ground];
private _model = [SCORCH, CRATER] select _isCrater;
private _mark = createSimpleObject [_model, _position, true];
if ( isNull _mark ) exitWith { WARNING_1("The model '%1' can't be created",_model); objNull };

// nobody collides with it. The roadway LOD of a crater stays, see CRATER_MAX
_mark setPhysicsCollisionFlag false;

(0 boundingBoxReal _mark) params ["_corner", "_opposite"];
(_opposite vectorDiff _corner) params ["_width", "_length"];

private _angle = ((_position select 0) * 7 + (_position select 1) * 13) % 360;
private _up = surfaceNormal _position;
private _side = vectorNormalized ([sin _angle, cos _angle, 0] vectorCrossProduct _up);
_mark setVectorDirAndUp [_up vectorCrossProduct _side, _up];
private _scale = _size / ((_width max _length) max 0.1);
private _lift = [0, -(_corner select 2) * _scale * CRATER_LIFT] select _isCrater;
_mark setPosASL (_position vectorAdd (_up vectorMultiply _lift));
// last, because a new direction resets the scale
_mark setObjectScale _scale;

private _cutter = objNull;
if ( !_isRoad ) then {
    private _class = ["Land_ClutterCutter_medium_F", "Land_ClutterCutter_small_F"] select (_size < SMALL_SIZE);
    _cutter = _class createVehicleLocal [0, 0, 0];
    _cutter setPosASL _position;
};

if ( isNil QGVAR(marks) ) then { GVAR(marks) = [] };
if ( count GVAR(marks) >= MARK_LIMIT ) then { deleteVehicle (GVAR(marks) deleteAt 0) };
GVAR(marks) pushBack [_mark, _cutter];

[{
    params ["_mark"];
    // the limit or storm_core_fnc_clearMarks was faster
    private _index = GETMGVAR(marks,[]) findIf { (_x select 0) isEqualTo _mark };
    if ( isNull _mark || { _index < 0 } ) exitWith {};
    deleteVehicle (GVAR(marks) deleteAt _index);
    if ( GVAR(marks) isEqualTo [] ) then { GVAR(marks) = nil };
}, [_mark], _seconds] call CBA_fnc_waitAndExecute;

_mark
