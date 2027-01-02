#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: the flight of a flock is over. It sits where it flew to and is uneasy for a while, or it is gone. After a calm move it
* is calm.
*
* Notes:
* - A startled flock that finds a vehicle or an aircraft still near its plant gets its points again and doesn't land: it
*   circles on, and after some rounds it has enough and moves to a plant nearby.
* - A flock whose plant was destroyed while it flew leaves the area.
* - A flock that left the area stays in the record with its home. The other machines don't know it any more.
*
* Arguments:
* 0: Flock, see storm_fx_avifauna_fnc_addFlock <HASHMAP>
*
* Return Value:
* None
*
* Example:
* [_flock] call storm_fx_avifauna_fnc_land
*
* Public: No
*/

params ["_flock"];

private _config = [] call FUNC(getConfig);
(_flock get "flight") params ["_pattern"];
private _position = _flock get "position";

_flock set ["flight", []];
_flock set ["isHidden", false];

// it circled before, and has a plant now: from here on it is a flock like any other
if ( _flock getOrDefault ["isSettling", false] ) then {
    _flock deleteAt "isSettling";
    _flock set ["isFixed", false];
};

if ( _pattern isEqualTo "leave" ) exitWith {
    [_flock, false] call FUNC(publish);
};

private _place = _flock get "place";
if ( _place isEqualType objNull && { isNull _place || { damage _place >= 1 } } ) exitWith {
    [_flock, 4, _position, false] call FUNC(takeOff);
};

private _isAway = false;
if ( _pattern isEqualTo "startle" ) then {
    private _traffic = [_position] call FUNC(getTraffic);
    if ( _traffic isNotEqualTo [] ) then {
        _traffic params ["_cause", "_source", "_points"];
        _isAway = ([_flock, _points, _source, _cause] call FUNC(frighten)) > 0;
    };
};
if ( _isAway ) exitWith {};

// after a calm move it is calm
_flock set ["mood", ["uneasy", "calm"] select (_pattern isEqualTo "move")];
_flock set ["timeMood", CBA_missionTime + (_config get "uneasytime")];
if ( _flock get "isPublic" ) then { [_flock] call FUNC(publish) };
