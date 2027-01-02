#include "..\script_component.hpp"

// tries per wanted plant, so a forest of palms doesn't keep the loop busy
#define TRIES 5

/*
* Author: Zorn
* Server: picks random plants of the terrain around a place that can drop leaves: trees and bushes, not destroyed,
* not hidden, and not of the kind "none" (palms, dead trees). Only the plants it picks are looked at closely, so a
* forest costs no more than a field.
*
* Arguments:
* 0: Position <ARRAY>
* 1: Radius in metres <NUMBER>
* 2: How many at most <NUMBER> (default: 10)
*
* Return Value:
* [plant, kind] for each, see storm_fx_leafabscission_fnc_getKind <ARRAY>
*
* Example:
* [getPosATL player, 80, 10] call storm_fx_leafabscission_fnc_findTrees
*
* Public: No
*/

params ["_position", "_radius", ["_count", 10]];

private _trees  = nearestTerrainObjects [_position, ["TREE", "SMALL TREE"], _radius, false, true];
private _bushes = nearestTerrainObjects [_position, ["BUSH"], _radius, false, true];
private _all = _trees + _bushes;
private _treeCount = count _trees;

// a Zeus deleted the helper of these
private _blocked = GETMGVAR(blocked,createHashMap);

private _found = [];
private _tries = 0;
while { count _found < _count && { _tries < _count * TRIES } && { _all isNotEqualTo [] } } do {
    _tries = _tries + 1;
    private _index = floor random count _all;
    private _plant = _all select _index;
    // the list keeps its order apart from this one, so the index still tells trees from bushes
    _all set [_index, objNull];
    if ( isNull _plant || { damage _plant >= 1 } || { isObjectHidden _plant } || { (str getPosWorld _plant) in _blocked } ) then { continue };

    private _kind = [_plant, _index >= _treeCount] call FUNC(getKind);
    if ( _kind isNotEqualTo "none" ) then { _found pushBack [_plant, _kind] };
};

_found
