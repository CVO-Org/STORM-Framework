#include "..\script_component.hpp"

// metres above the object, or above the ground where that is higher
#define HEIGHT 5

/*
* Author: Zorn
* Calculates where the next sound comes from. The stronger the storm, the closer.
*
* Notes:
* - At the height of the object and not on the ground, or nobody in an aircraft would hear it.
*
* Arguments:
* 0: Values of the effect preset <HASHMAP>
* 1: Object to place the sound around <OBJECT>
* 2: Intensity, limited to 0..1 <NUMBER>
*
* Return Value:
* Position ASL <ARRAY>
*
* Example:
* [_preset, player, 0.5] call storm_core_sound_fnc_getPosition
*
* Public: No
*/

params ["_preset", "_object", "_intensity"];

private _distance = linearConversion [0, 1, _intensity, _preset get "distancemax", _preset get "distancemin", true];

private _direction = _preset get "direction";
if !( _direction isEqualType 0 ) then {
    // windDir is where the wind blows to
    _direction = [random 360, windDir + 180] select (_direction == "WIND");
};

private _position = getPosASL _object vectorAdd [_distance * sin _direction, _distance * cos _direction, 0];

private _ground = (getTerrainHeightASL _position) max 0;
_position set [2, ((_position select 2) max _ground) + HEIGHT];

_position
