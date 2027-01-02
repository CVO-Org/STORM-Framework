#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: a machine says where its units have made noise, see storm_fx_avifauna_fnc_sendCells. The places remember it. No flock
* takes off from this: what a flock notices is reported at once, see storm_fx_avifauna_fnc_report.
*
* Arguments:
* 0: Cells, [column, row] each <ARRAY>
* 1: Points of each cell, before "Sensitivity" <ARRAY>
*
* Return Value:
* None
*
* Example:
* [[[12, 40]], [6]] call storm_fx_avifauna_fnc_addCells
*
* Public: No
*/

params ["_cells", "_points"];

private _sensitivity = ([] call FUNC(getValues)) get "sensitivity";
if ( _sensitivity <= 0 ) exitWith {};

private _size = ([] call FUNC(getConfig)) get "cellsize";
{
    _x params ["_column", "_row"];
    [(_points select _forEachIndex) * _sensitivity, [(_column + 0.5) * _size, (_row + 0.5) * _size, 0]] call FUNC(addPoints);
} forEach _cells;
