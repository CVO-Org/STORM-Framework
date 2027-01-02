#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: returns how afraid the birds are at a place right now, or a flock that sits there.
*
* Notes:
* - Points halve every halfLife seconds of CfgStorm_Avifauna, times the setting "Quiet time".
* - The fright of a place is the highest value of its cell and the eight cells around it (storm_fx_avifauna_cells,
*   [column, row] -> [points, time]). So a fight 50 m away in the next cell counts too.
* - The fright of a flock is the larger one of its own value and that of its place. So a flock that comes to a place where a fight
*   is going on is afraid from the start, and a single shot next to its tree doesn't count twice.
* - A long fight gives its place hundreds of points, which is what keeps the flocks away for an hour. For what a flock does
*   the place can be capped, so that only what happens to the flock itself makes it leave the area.
*
* Arguments:
* 0: Position <ARRAY>
* 1: Own fright of a flock, [points, time when they were counted] <ARRAY> (default: none)
* 2: Time <NUMBER> (default: CBA_missionTime)
* 3: Points the place counts with at most <NUMBER> (default: no limit)
*
* Return Value:
* Points <NUMBER>
*
* Example:
* [getPosASL player] call storm_fx_avifauna_fnc_getFright
*
* Public: No
*/

params ["_position", ["_own", [0, 0]], ["_time", CBA_missionTime], ["_placeMax", 1e10]];

private _config = [] call FUNC(getConfig);
private _halfLife = (_config get "halflife") * (GETMGVAR(set_quietTime,1) max 0.01);
private _size = _config get "cellsize";

private _fnc_now = {
    params ["_points", "_since"];
    _points * 0.5 ^ ((_time - _since) / _halfLife)
};

private _place = 0;

private _column = floor ((_position select 0) / _size);
private _row = floor ((_position select 1) / _size);
private _cells = GVAR(cells);
for "_cellX" from (_column - 1) to (_column + 1) do {
    for "_cellY" from (_row - 1) to (_row + 1) do {
        private _cell = _cells get [_cellX, _cellY];
        if ( !isNil "_cell" ) then { _place = _place max (_cell call _fnc_now) };
    };
};

(_own call _fnc_now) max (_place min _placeMax)
