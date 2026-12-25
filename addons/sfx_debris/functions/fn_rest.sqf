#include "..\script_component.hpp"

// an object that is this many times higher than wide lies on its side
#define TALL 1.2

// share of the height that is above the ground, so nothing floats on a slope
#define ABOVE_GROUND 0.85

/*
* Author: Zorn
* Client: lays an object down on the surface where it stays.
*
* Arguments:
* 0: Object, one of storm_sfx_debris_objects <HASHMAP>
*
* Return Value:
* None
*
* Example:
* [_entry] call storm_sfx_debris_fnc_rest
*
* Public: No
*/

params ["_entry"];

private _flight = _entry get "flight";
private _normal = _flight get "restnormal";
private _scale = _entry get "scale";
private _corner = _entry get "corner";
((_entry get "opposite") vectorDiff _corner) params ["_width", "_length", "_height"];

private _side = vectorNormalized ((_flight get "axis") vectorCrossProduct _normal);
private _isTall = _height > TALL * (_width max _length);
private _bottom = -(_corner select ([2, 1] select _isTall)) * _scale * ABOVE_GROUND;
private _position = (_flight get "rest") vectorAdd (_normal vectorMultiply _bottom);

([[_side, _normal], [_normal, _side]] select _isTall) params ["_direction", "_up"];
[_entry, _position, _direction, _up] call FUNC(move);

_entry set ["position", _position];
_entry set ["direction", _direction];
_entry set ["up", _up];
_entry set ["depth", ([_height, _length] select _isTall) * _scale];
_entry set ["end", CBA_missionTime + (_flight get "lifetime")];
_entry set ["phase", PHASE_REST];

// three times as wide as the object, a crater a bit more
private _isCrater = _flight get "crater";
[_flight get "rest", (_flight get "size") * ([3, 4] select _isCrater), _flight get "mark", _isCrater] call EFUNC(core,placeMark);
