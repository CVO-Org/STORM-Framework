#include "..\script_component.hpp"

/*
* Author: Zorn
* Server, every 2 seconds: picks the trees and sends the list to every machine, also to those that join later.
* The list is only sent when it has changed.
*
* Notes:
* - storm_sfx_leaves_active holds the trees chosen around the players, see storm_sfx_leaves_fnc_selectTrees.
* - storm_sfx_leaves_fixed holds the trees of the modules: [tree, effect preset, intensity, time when it stops or -1, kind,
*   [helper object] or []]. The leaves stop when the helper object is deleted.
* - storm_sfx_leaves_sent is the last list that was sent: [tree, effect preset, intensity, kind] for each.
* - storm_sfx_leaves_blocked holds the trees whose helper a Zeus deleted: their position as text -> true. No storm and no
*   background chooses them, until a storm ends or nothing wants leaves any more.
* - A tree that is chosen and has a module at once counts once, with the stronger intensity.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_sfx_leaves_fnc_serverTick
*
* Public: No
*/

// Called from a script that can suspend, a second tick could run in the middle of this one, and both would create helpers
if ( canSuspend ) exitWith { isNil { [] call FUNC(serverTick) }; };

// a Zeus deleted the helper: the leaves of this tree stop, and it isn't chosen again for now
private _lost = [];
{ if ( isNull _y ) then { _lost pushBack _x } } forEach GETMGVAR(helpers,createHashMap);
{
    _x params ["_tree", "", "", "", "", "_helpers"];
    if ( objNull in _helpers && { !isNull _tree } ) then { _lost pushBack str getPosWorld _tree };
} forEach GETMGVAR(fixed,[]);
if ( _lost isNotEqualTo [] ) then {
    if ( isNil QGVAR(blocked) ) then { GVAR(blocked) = createHashMap };
    {
        GVAR(blocked) set [_x, true];
        GETMGVAR(helpers,createHashMap) deleteAt _x;
    } forEach _lost;
    if ( !isNil QGVAR(active) ) then { GVAR(active) = GVAR(active) select { !((str getPosWorld (_x select 0)) in _lost) } };
    if ( !isNil QGVAR(fixed) )  then { GVAR(fixed)  = GVAR(fixed)  select { !((str getPosWorld (_x select 0)) in _lost) } };
};

private _source = [] call FUNC(getSource);
private _list = [];

if ( _source isEqualTo [] ) then {
    GVAR(active) = nil;
} else {
    _source params ["_name", "_values", "_intensity"];
    private _targets = call FUNC(getTargets);
    // the one in the densest fog: a pilot above it must not bring back the trees that nobody on the ground can see
    private _visibility = 20000;
    { _visibility = _visibility min ([(getPosASL _x) select 2] call EFUNC(core,getVisibility)) } forEach _targets;
    GVAR(active) = [_targets, _values, _intensity, GETMGVAR(active,[]), FUNC(findTrees), CBA_missionTime, _visibility, wind] call FUNC(selectTrees);

    private _sent = (round (_intensity / INTENSITY_STEP) * INTENSITY_STEP) max INTENSITY_STEP;
    { _list pushBack [_x select 0, _name, _sent, _x select 1] } forEach GVAR(active);
};

if ( !isNil QGVAR(fixed) ) then {
    GVAR(fixed) = GVAR(fixed) select {
        _x params ["_tree", "", "", "_timeEnd", "", "_helpers"];
        private _stays = !isNull _tree && { damage _tree < 1 }
            && { _timeEnd < 0 || { CBA_missionTime < _timeEnd } }
            && { !(objNull in _helpers) };
        if ( !_stays ) then { [_x] call FUNC(removeHelper) };
        _stays
    };

    {
        _x params ["_tree", "_name", "_intensity", "", "_kind"];

        private _index = _list findIf { (_x select 0) isEqualTo _tree };
        if ( _index < 0 ) then {
            _list pushBack [_tree, _name, _intensity, _kind];
            continue;
        };
        if ( _intensity > ((_list select _index) select 2) ) then { _list set [_index, [_tree, _name, _intensity, _kind]] };
    } forEach GVAR(fixed);

    if ( GVAR(fixed) isEqualTo [] ) then { GVAR(fixed) = nil };
};

[_list] call FUNC(updateHelpers);

if ( _list isNotEqualTo GETMGVAR(sent,[]) ) then {
    GVAR(sent) = _list;
    [QGVAR(trees), [_list], QGVAR(trees)] call CBA_fnc_globalEventJIP;
};

if ( _list isNotEqualTo [] ) exitWith {};

// nothing to show: a late joiner needs nothing, and without any wish for leaves the loop ends
if ( !isNil QGVAR(sent) ) then {
    [QGVAR(trees)] call CBA_fnc_removeGlobalEventJIP;
    GVAR(sent) = nil;
};

if ( !isNil QGVAR(loopHandle) && { isNil QGVAR(fixed) } && { isNil QGVAR(slots) } && { GETMGVAR(set_background,"") isEqualTo "" } ) then {
    [GVAR(loopHandle)] call CBA_fnc_removePerFrameHandler;
    GVAR(loopHandle) = nil;
    GVAR(kinds) = nil;
    GVAR(blocked) = nil;
};
