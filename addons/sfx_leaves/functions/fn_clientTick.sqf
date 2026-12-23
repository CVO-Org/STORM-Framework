#include "..\script_component.hpp"

/*
* Author: Zorn
* Client, every second: keeps a particle source in the crown of every tree of the list that is near the camera.
* Removes the sources of trees that left the list, are destroyed or too far away, and ends itself with the last one.
*
* Notes:
* - storm_sfx_leaves_sources holds the position of the tree as text -> [tree, effect preset, [intensity, setting, kind],
*   [particle source, interval without the limit] for each].
* - Runs every second, so a change of the client setting needs no handler of its own.
* - All sources together drop at most MAX_DROPS per second: above that, every interval is stretched by the same factor.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_sfx_leaves_fnc_clientTick
*
* Public: No
*/

private _strength = GETMGVAR(set_strength,1);
private _camera = [] call EFUNC(core,getFollowObject);
private _wanted = createHashMap;

if ( _strength > 0 && { !isNull _camera } ) then {
    {
        _x params ["_tree", "_name", "_intensity", "_kind"];
        if ( isNull _tree || { damage _tree >= 1 } || { _camera distance _tree > VIEW_DISTANCE } ) then { continue };

        private _key = str getPosWorld _tree;
        _wanted set [_key, true];

        private _current = GVAR(sources) getOrDefault [_key, []];
        if ( _current isNotEqualTo [] ) then {
            if ( (_current select 1) isEqualTo _name && { (_current select 2) isEqualTo [_intensity, _strength, _kind] } ) then { continue };
            { deleteVehicle (_x select 0) } forEach (_current select 3);
        };

        private _sources = [_tree, _name, _intensity * _strength, _kind] call FUNC(createSources);
        GVAR(sources) set [_key, [_tree, _name, [_intensity, _strength, _kind], _sources]];
    } forEach GETMGVAR(trees,[]);
};

{
    if ( _x in _wanted ) then { continue };
    { deleteVehicle (_x select 0) } forEach (_y select 3);
    GVAR(sources) deleteAt _x;
} forEach +GVAR(sources);

private _all = [];
{ _all append (_y select 3) } forEach GVAR(sources);
private _drops = 0;
{ _drops = _drops + 1 / (_x select 1) } forEach _all;
private _stretch = (_drops / MAX_DROPS) max 1;
{ (_x select 0) setDropInterval ((_x select 1) * _stretch) } forEach _all;

if ( count GVAR(sources) > 0 || { GETMGVAR(trees,[]) isNotEqualTo [] } ) exitWith {};

[GVAR(clientHandle)] call CBA_fnc_removePerFrameHandler;
GVAR(clientHandle) = nil;
GVAR(sources) = nil;
GVAR(trees) = nil;
