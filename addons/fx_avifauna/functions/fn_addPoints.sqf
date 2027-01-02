#include "..\script_component.hpp"

// Cells the server remembers at most. Beyond that, those that are calm again are dropped
#define CELLS_MAX 400

/*
* Author: Zorn
* Server: adds points of fright to what is there already, which has got less since it was counted. With a position the points go
* to the cell of that place, otherwise to the value that is passed.
*
* Arguments:
* 0: Points <NUMBER>
* 1: Position of the place, or the fright of a flock, [points, time when they were counted] <ARRAY>
* 2: Time <NUMBER> (default: CBA_missionTime)
*
* Return Value:
* The new value, [points, time] <ARRAY>
*
* Example:
* [2, getPosASL player] call storm_fx_avifauna_fnc_addPoints
*
* Public: No
*/

params ["_points", "_target", ["_time", CBA_missionTime]];

private _config = [] call FUNC(getConfig);
private _halfLife = (_config get "halflife") * (GETMGVAR(set_quietTime,1) max 0.01);

private _fnc_add = {
    params ["_old", "_since"];
    [_old * 0.5 ^ ((_time - _since) / _halfLife) + _points, _time]
};

// the fright of a flock
if ( count _target isEqualTo 2 ) exitWith { _target call _fnc_add };

private _size = _config get "cellsize";
private _key = [floor ((_target select 0) / _size), floor ((_target select 1) / _size)];
private _cells = GVAR(cells);
private _value = (_cells getOrDefault [_key, [0, _time]]) call _fnc_add;
_cells set [_key, _value];

if ( count _cells > CELLS_MAX ) then {
    private _calm = _config get "calm";
    {
        _y params ["_old", "_since"];
        if ( _old * 0.5 ^ ((_time - _since) / _halfLife) < _calm ) then { _cells deleteAt _x };
    } forEach +_cells;
};

_value
