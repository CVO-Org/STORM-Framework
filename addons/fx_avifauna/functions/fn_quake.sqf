#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: an earthquake frightens the flocks around a player who feels it. They go up at once, all around, and how far they go
* depends on its strength, see CfgStorm_Avifauna >> Causes >> earthquake.
*
* Notes:
* - Every player within the radius of the quake tells the server, see storm_core_noise. What arrives within QUAKE_TIME seconds
*   is the same quake, and a flock gets its points only once per quake.
* - The place doesn't remember a quake, only the flocks do.
*
* Arguments:
* 0: Position ASL of a player who feels it <ARRAY>
* 1: Strength, 0 to 3 <NUMBER> (default: 0)
*
* Return Value:
* Ids of the flocks that were frightened by this call <ARRAY>
*
* Example:
* [getPosASL player, 2] call storm_fx_avifauna_fnc_quake
*
* Public: No
*/

params ["_position", ["_strength", 0]];

private _sensitivity = ([] call FUNC(getValues)) get "sensitivity";
if ( _sensitivity <= 0 ) exitWith { [] };

private _time = CBA_missionTime;
GETMGVAR(quake,[]) params [ ["_timeStart", -QUAKE_TIME], ["_done", []] ];
if ( _time - _timeStart > QUAKE_TIME ) then {
    _timeStart = _time;
    _done = [];
};

private _cause = ([] call FUNC(getConfig)) get "causes" get "earthquake";
private _levels = _cause get "strengthpoints";
private _points = (_levels select ((round _strength) max 0 min (count _levels - 1))) * _sensitivity;
private _distance = (_cause get "distance") * _sensitivity;

private _ids = [];
{
    if ( _x in _done || { (_y get "level") isEqualTo 4 && { (_y get "flight") isEqualTo [] } } ) then { continue };

    private _place = [_y get "position", _y get "flight", _y get "seed", _time] call FUNC(getPosition);
    if ( _place distance2D _position > _distance ) then { continue };

    _done pushBack _x;
    _ids pushBack _x;
    // the cause is where the flock is: it has no direction to flee from
    [_y, _points, _place, "earthquake"] call FUNC(frighten);
} forEach GVAR(record);

GVAR(quake) = [_timeStart, _done];

_ids
