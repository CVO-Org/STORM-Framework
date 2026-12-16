#include "..\script_component.hpp"

// how far a sound can be heard, compared with the longest distance of the preset. The second and third value are metres
#define RANGE_FACTOR 1.5
#define RANGE_MIN 50
#define RANGE_MAX 5000

// the intensity of a single sound is up to 20 % higher or lower, so that pauses and distances aren't all the same
#define VARIATION 0.2

/*
* Author: Zorn
* Plays the next sound of a slot, at a place that depends on the intensity.
*
* Arguments:
* 0: Slot ID <STRING>
*
* Return Value:
* None
*
* Example:
* ["sound_storm_fx_sound_WindLong"] call storm_fx_sound_fnc_play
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

_helper setPosASL ([_preset, _object, (_data get "intensity") * (_data get "variation")] call FUNC(getPosition));

// every sound once, in random order, then all of them again
if ( (_data get "queue") isEqualTo [] ) then { _data set ["queue", +(_data get "sounds")] };
private _queue = _data get "queue";
private _sound = _queue deleteAt (floor random count _queue);

private _range = (((_preset get "distancemax") * RANGE_FACTOR) max RANGE_MIN) min RANGE_MAX;

_data set ["source", _helper say3D [_sound, _range]];
_data set ["pauseStart", CBA_missionTime];
_data set ["variation", 1 - VARIATION + random (2 * VARIATION)];
