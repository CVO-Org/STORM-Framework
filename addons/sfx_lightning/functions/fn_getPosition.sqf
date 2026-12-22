#include "..\script_component.hpp"

// a place can be too close to another player, then the next one is tried
#define ATTEMPTS 5

/*
* Author: Zorn
* Looks for a random place for a strike near a player.
*
* Arguments:
* 0: Values of the effect preset <HASHMAP>
* 1: Player to place the strike around <OBJECT>
* 2: All players, none of them gets a strike closer than distanceMin <ARRAY>
*
* Return Value:
* Position ASL, [] if there is no place right now <ARRAY>
*
* Example:
* [_values, player, [player]] call storm_sfx_lightning_fnc_getPosition
*
* Public: No
*/

params ["_values", "_player", "_players"];

private _min = _values get "distancemin";
private _max = (_values get "distancemax") max _min;
private _center = getPosASL _player;
private _result = [];

for "_i" from 1 to ATTEMPTS do {
    private _distance = _min + random (_max - _min);
    private _direction = random 360;
    private _position = _center vectorAdd [_distance * sin _direction, _distance * cos _direction, 0];

    // a tall object can be closer to a player than the random place was
    _position = [_position, _values get "attraction"] call FUNC(getStrikePoint);
    if ( _players findIf { _x distance2D _position < _min } isEqualTo -1 ) exitWith { _result = _position };
};

_result
