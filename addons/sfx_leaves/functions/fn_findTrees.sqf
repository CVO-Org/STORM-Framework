#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: finds the plants of the terrain around a place that can drop leaves: trees and bushes, not destroyed,
* and not of the kind "none" (palms, dead trees).
*
* Arguments:
* 0: Position <ARRAY>
* 1: Radius in metres <NUMBER>
*
* Return Value:
* [plant, kind] for each, see storm_sfx_leaves_fnc_getKind <ARRAY>
*
* Example:
* [getPosATL player, 80] call storm_sfx_leaves_fnc_findTrees
*
* Public: No
*/

params ["_position", "_radius"];

private _found = [];
{
    _x params ["_types", "_isBush"];
    {
        if ( damage _x >= 1 ) then { continue };
        private _kind = [_x, _isBush] call FUNC(getKind);
        if ( _kind isNotEqualTo "none" ) then { _found pushBack [_x, _kind] };
    } forEach (nearestTerrainObjects [_position, _types, _radius, false, true]);
} forEach [ [["TREE", "SMALL TREE"], false], [["BUSH"], true] ];

_found
