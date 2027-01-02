#include "..\script_component.hpp"

// how far a sound can be heard, compared with the longest distance of the preset. The second and third value are metres
#define RANGE_FACTOR 1.5
#define RANGE_MIN 50
#define RANGE_MAX 5000

// the intensity of a single sound is up to 20 % higher or lower, so that pauses and distances aren't all the same
#define VARIATION 0.2

// seconds between two searches for a building in open terrain
#define SEARCH_INTERVAL 3

/*
* Author: Zorn
* Plays the next 3D sound of a slot: at the corner of a building, or at a place that depends on the intensity.
*
* Arguments:
* 0: Slot ID <STRING>
*
* Return Value:
* None
*
* Example:
* ["sound_storm_fx_wind_WindLong"] call storm_core_sound_fnc_play
*
* Public: No
*/

params ["_slot"];

// no unit for a moment, for example during a respawn: the next run of the timer tries again
private _object = [] call EFUNC(core,getFollowObject);
if ( isNull _object ) exitWith {};

private _data = GVAR(slots) get _slot;
private _preset = _data get "preset";
private _helper = _data get "helper";

private _position = [];
if ( (_preset get "type") == "corner" && { CBA_missionTime >= (_data get "nextSearch") } ) then {
    _position = [_object, _preset get "distancemax"] call FUNC(getCorner);
    _data set ["nextSearch", CBA_missionTime + SEARCH_INTERVAL];
};

// no building nearby: wait for the longest pause, whatever the intensity is. Until then a building can still come closer
private _wait = (_preset get "type") == "corner" && { CBA_missionTime < (_data get "pauseStart") + (_preset get "pausemax") };
if ( _position isEqualTo [] && _wait ) exitWith {};

if ( _position isEqualTo [] ) then {
    _position = [_preset, _object, (_data get "intensity") * (_data get "variation")] call FUNC(getPosition);
};
_helper setPosASL _position;

private _sound = [_data] call FUNC(nextSound);

private _range = (((_preset get "distancemax") * RANGE_FACTOR) max RANGE_MIN) min RANGE_MAX;

_data set ["source", _helper say3D [_sound, _range]];
_data set ["pauseStart", CBA_missionTime];
_data set ["variation", 1 - VARIATION + random (2 * VARIATION)];
