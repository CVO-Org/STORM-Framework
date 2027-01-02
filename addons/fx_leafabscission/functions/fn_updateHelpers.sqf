#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: gives every tree that drops leaves a helper object while there is a Zeus, and deletes those that are no longer needed.
* Trees of the modules keep the module as their helper.
*
* Notes:
* - storm_fx_leafabscission_helpers holds the position of the tree as text -> helper object. The text, because a reference to
*   a tree of the terrain can become null.
* - storm_fx_leafabscission_curators holds the Zeuses that have got the helpers already, so one that comes later gets them too.
*
* Arguments:
* 0: Trees that drop leaves: [tree, effect preset, intensity, kind] for each <ARRAY>
*
* Return Value:
* None
*
* Example:
* [_list] call storm_fx_leafabscission_fnc_updateHelpers
*
* Public: No
*/

params ["_list"];

private _curators = allCurators;
private _helpers = GETMGVAR(helpers,createHashMap);

// modules and helpers of scripts
private _own = [];
private _treesWithOwn = [];
{
    _x params ["_tree", "", "", "", "", "_objects"];
    if ( _objects isEqualTo [] ) then { continue };
    _own append _objects;
    _treesWithOwn pushBack str getPosWorld _tree;
} forEach GETMGVAR(fixed,[]);

// key -> tree
private _wanted = createHashMap;
if ( _curators isNotEqualTo [] ) then {
    {
        _x params ["_tree"];
        private _key = str getPosWorld _tree;
        if !( _key in _treesWithOwn ) then { _wanted set [_key, _tree] };
    } forEach _list;
};

{
    if ( !isNull _y && { _x in _wanted } ) then { continue };
    _helpers deleteAt _x;
    // the server deletes it, not a Zeus
    _y removeAllEventHandlers "Deleted";
    deleteVehicle _y;
} forEach +_helpers;

// a Zeus that wasn't there before gets what already exists
private _newCurators = _curators - GETMGVAR(curators,[]);
if ( _newCurators isNotEqualTo [] ) then {
    private _existing = _own + values _helpers;
    { _x addCuratorEditableObjects [_existing, false] } forEach _newCurators;
};

private _created = [];
{
    if ( _x in _helpers ) then { continue };
    // a plain logic, not a module: nothing runs when it is created, and players without Zeus don't see it
    private _helper = (createGroup [sideLogic, true]) createUnit [QGVAR(Helper), getPosATL _y, [], 0, "CAN_COLLIDE"];
    _helper setPosATL getPosATL _y;
    _helpers set [_x, _helper];
    _created pushBack _helper;
} forEach _wanted;
if ( _created isNotEqualTo [] ) then { [_created] call FUNC(shareHelper) };

GVAR(helpers) = _helpers;
GVAR(curators) = _curators;
if ( _list isEqualTo [] ) then {
    GVAR(helpers) = nil;
    GVAR(curators) = nil;
};
