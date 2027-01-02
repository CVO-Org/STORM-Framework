#include "..\script_component.hpp"

// a place or the way there can be too close to a player, then the next one is tried
#define ATTEMPTS 5

// Fewest points of the way that are compared with the players. A long way has more: they are never further apart than distanceMin
#define WAY_POINTS 10

// metres beyond distanceMax in which other players can still be close to the way
#define WAY_RANGE 200

/*
* Author: Zorn
* Looks for a random flight that ends near a player.
*
* Arguments:
* 0: Values of the effect preset <HASHMAP>
* 1: Player to place the impact around <OBJECT>
* 2: All players, no object comes closer than distanceMin to any of them <ARRAY>
*
* Return Value:
* Flight, see storm_sfx_debris_fnc_traceFlight. Empty if there is none right now <HASHMAP>
*
* Example:
* [_values, player, [player]] call storm_sfx_debris_fnc_findFlight
*
* Public: No
*/

params ["_values", "_player", "_players"];

private _min = _values get "distancemin";
private _max = (_values get "distancemax") max _min;
private _center = getPosASL _player;
private _near = _players select { _x distance2D _center < _max + WAY_RANGE };
private _result = createHashMap;

for "_i" from 1 to ATTEMPTS do {
    private _distance = _min + random (_max - _min);
    private _direction = random 360;
    private _target = _center vectorAdd [_distance * sin _direction, _distance * cos _direction, 0];
    _target set [2, (getTerrainHeightASL _target) max 0];

    private _flight = [_values, _target] call FUNC(aimFlight);
    if !( [_flight] call FUNC(traceFlight) ) then { continue };

    if ( _min > 0 ) then {
        private _impact = _flight get "impact";
        private _time = _flight get "time";
        private _points = WAY_POINTS max ceil ((_impact vectorDistance (_flight get "start")) / _min);
        private _way = [];
        for "_j" from 0 to _points do { _way pushBack ([_flight, _time * _j / _points] call FUNC(getPoint)) };

        private _close = _near findIf {
            private _position = getPosASL _x;
            _position distance2D _impact < _min || { _way findIf { _x vectorDistance _position < _min } > -1 }
        };
        if ( _close > -1 ) then { continue };
    };

    _result = _flight;
    break;
};

_result
