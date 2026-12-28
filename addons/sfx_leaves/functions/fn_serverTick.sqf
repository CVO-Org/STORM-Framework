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
};
