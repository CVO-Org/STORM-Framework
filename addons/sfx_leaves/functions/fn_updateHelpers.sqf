#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: gives every tree that drops leaves a helper object while there is a Zeus, and deletes those that are no longer needed.
* Trees of the modules keep the module as their helper.
*
* Notes:
* - storm_sfx_leaves_helpers holds the position of the tree as text -> helper object. The text, because a reference to
*   a tree of the terrain can become null.
* - storm_sfx_leaves_curators holds the Zeuses that have got the helpers already, so one that comes later gets them too.
*
* Arguments:
* 0: Trees that drop leaves: [tree, effect preset, intensity, kind] for each <ARRAY>
*
* Return Value:
* None
*
* Example:
* [_list] call storm_sfx_leaves_fnc_updateHelpers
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

// key -> [tree, class of the helper]
private _wanted = createHashMap;
if ( _curators isNotEqualTo [] ) then {
    {
        _x params ["_tree", "_name"];
        private _key = str getPosWorld _tree;
        if ( _key in _treesWithOwn ) then { continue };
        private _class = switch ( toLowerANSI _name ) do {
            case toLowerANSI QGVAR(Breeze): { QGVAR(Helper_Breeze) };
            case toLowerANSI QGVAR(Storm):  { QGVAR(Helper_Storm) };
            default { QGVAR(Helper) };
        };
        _wanted set [_key, [_tree, _class]];
    } forEach _list;
};

{
    if ( typeOf _y isEqualTo ((_wanted getOrDefault [_x, []]) param [1, ""]) ) then { continue };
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
    _y params ["_tree", "_class"];
    // a plain logic, not a module: nothing runs when it is created, and players without Zeus don't see it
    private _helper = (createGroup [sideLogic, true]) createUnit [_class, getPosATL _tree, [], 0, "CAN_COLLIDE"];
    _helper setPosATL getPosATL _tree;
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
