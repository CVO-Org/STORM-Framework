#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: moves an object with its trail and its light.
*
* Arguments:
* 0: Object, one of storm_sfx_debris_objects <HASHMAP>
* 1: Position ASL of the centre of the model <ARRAY>
* 2: vectorDir <ARRAY>
* 3: vectorUp <ARRAY>
*
* Return Value:
* None
*
* Example:
* [_entry, _position, [0, 1, 0], [0, 0, 1]] call storm_sfx_debris_fnc_move
*
* Public: No
*/

params ["_entry", "_position", "_direction", "_up"];

private _object = _entry get "object";
_object setVectorDirAndUp [_direction, _up];
_object setPosWorld _position;

// last, because a new direction resets the scale
private _scale = _entry get "scale";
if ( _scale isNotEqualTo 1 ) then { _object setObjectScale _scale };

{ _x setPosASL _position } forEach (_entry get "sources");
private _light = _entry get "light";
if ( !isNull _light ) then { _light setPosASL _position };
