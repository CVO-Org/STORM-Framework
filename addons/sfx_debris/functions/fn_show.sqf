#include "..\script_component.hpp"

// metres from the camera to the impact. Further away there is nothing to see
#define VISIBLE_DISTANCE 1500
// the same for those from LARGE_SIZE on, like a large meteor
#define VISIBLE_DISTANCE_LARGE 5000
#define LARGE_SIZE 2
// and for objects that are smaller than SMALL_SIZE, like hailstones. Those around other players would only take up the limit below
#define VISIBLE_DISTANCE_SMALL 40

// most objects at once on a client, the oldest one makes room. See "Debris" in DESIGN.md
#define OBJECT_LIMIT 40

/*
* Author: Zorn
* Client: shows an object from its flight to its end. Everything is local, and none of it can harm anything.
*
* Notes:
* - storm_sfx_debris_objects holds one HashMap for each object. It only exists while there are objects, like the per-frame handler.
*
* Arguments:
* 0: Flight, is not changed <HASHMAP>
*
* Return Value:
* None
*
* Example:
* [_flight] call storm_sfx_debris_fnc_show
*
* Public: No
*/

if ( !hasInterface ) exitWith {};

params ["_flight"];

// the camera, so it is also right for Zeus and spectators
private _size = _flight get "size";
private _visible = switch ( true ) do {
    case ( _flight getOrDefault ["insky", false] ): { VISIBLE_DISTANCE_SKY };
    case ( _size >= LARGE_SIZE ): { VISIBLE_DISTANCE_LARGE };
    case ( _size > 0 && { _size < SMALL_SIZE } ): { VISIBLE_DISTANCE_SMALL };
    default { VISIBLE_DISTANCE };
};
if ( (AGLToASL positionCameraToWorld [0, 0, 0]) vectorDistance (_flight get "impact") > _visible ) exitWith {};

private _start = _flight get "start";
private _object = createSimpleObject [_flight get "model", _start, true];
if ( isNull _object ) exitWith { WARNING_1("Debris: the model '%1' can't be created",_flight get "model") };

_object setVariable [QGVAR(isDebris), true];
// only for the eyes: it must not push a player or stop a car
_object setPhysicsCollisionFlag false;

(0 boundingBoxReal _object) params ["_corner", "_opposite"];
private _longest = selectMax (_opposite vectorDiff _corner);
private _scale = if ( _size > 0 && { _longest > 0 } ) then { _size / _longest } else { 1 };

private _light = objNull;
if ( (_flight get "glow") > 0 ) then {
    _light = "#lightpoint" createVehicleLocal [0, 0, 0];
    _light setLightColor [1, 0.4, 0.1];
    _light setLightAmbient [1, 0.4, 0.1];
    _light setLightBrightness (_flight get "glow");
};

private _entry = createHashMapFromArray [
    ["object", _object],
    ["flight", _flight],
    ["phase", PHASE_FLIGHT],
    ["start", CBA_missionTime],
    ["scale", _scale],
    ["corner", _corner],
    ["opposite", _opposite],
    ["light", _light],
    ["flash", objNull],
    ["sources", [_flight get "trail", _start] call FUNC(createSources)],
    ["bursts", [_flight get "begin", _start] call FUNC(createSources)],
    ["burstend", CBA_missionTime + BURST_TIME]
];

if ( isNil QGVAR(objects) ) then {
    GVAR(objects) = [];
    [FUNC(animate), 0] call CBA_fnc_addPerFrameHandler;
};
if ( count GVAR(objects) >= OBJECT_LIMIT ) then { [GVAR(objects) deleteAt 0] call FUNC(deleteObject) };
GVAR(objects) pushBack _entry;

[_entry] call FUNC(animateObject);
