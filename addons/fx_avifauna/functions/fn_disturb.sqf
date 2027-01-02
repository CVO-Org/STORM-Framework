#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: something that frightens birds has happened at a place. The place remembers it, and every flock that notices it gets
* its points, the nearest first, see storm_fx_avifauna_fnc_getPoints and storm_fx_avifauna_fnc_frighten.
*
* Notes:
* - At 0 % of the setting "Sensitivity" nothing of this frightens a bird.
* - A flock that has left the area hears nothing.
* - A flock that is just outside the distance of the cause stays, and gets uneasy, see storm_fx_avifauna_fnc_unsettle.
*
* Arguments:
* 0: Position ASL <ARRAY>
* 1: Cause, a class of CfgStorm_Avifauna >> Causes in lower case <STRING>
* 2: Direction of a shot as a vector of length 1 <ARRAY> (default: none)
* 3: The place remembers it. False when the machine of the shooter reports the places by itself <BOOL> (default: true)
*
* Return Value:
* Ids of the flocks that got points <ARRAY>
*
* Example:
* [getPosASL player, "explosion"] call storm_fx_avifauna_fnc_disturb
*
* Public: No
*/

params ["_source", "_cause", ["_direction", []], ["_isPlace", true]];

private _sensitivity = ([] call FUNC(getValues)) get "sensitivity";
if ( _sensitivity <= 0 ) exitWith { [] };

private _config = ([] call FUNC(getConfig)) get "causes" get _cause;
if ( isNil "_config" ) exitWith { [] };

private _time = CBA_missionTime;
if ( _isPlace && { (_config get "place") isEqualTo 1 } ) then {
    [(_config get "points") * _sensitivity, _source, _time] call FUNC(addPoints);
};

private _share = ([] call FUNC(getConfig)) get "uneasyshare";
private _near = [];
{
    if ( (_y get "level") isEqualTo 4 && { (_y get "flight") isEqualTo [] } ) then { continue };

    private _place = [_y get "position", _y get "flight", _y get "seed", _time] call FUNC(getPosition);
    ([_place, _source, _cause, _direction, _sensitivity] call FUNC(getPoints)) params ["_points", "_label"];
    if ( _points > 0 ) then {
        _near pushBack [_place distance _source, _x, _points, _label];
    } else {
        if ( (([_place, _source, _cause, _direction, _sensitivity * _share] call FUNC(getPoints)) select 0) > 0 ) then { [_y] call FUNC(unsettle) };
    };
} forEach GVAR(record);

_near sort true;
{
    _x params ["", "_id", "_points", "_label"];
    [GVAR(record) get _id, _points, _source, _label] call FUNC(frighten);
} forEach _near;

_near apply { _x select 1 }
