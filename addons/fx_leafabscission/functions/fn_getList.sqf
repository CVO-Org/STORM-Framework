#include "..\script_component.hpp"

/*
* Author: Zorn
* Server, in every run of the loop: makes the list that the clients get. The trees chosen around the players, and those of the
* modules and scripts. Drops the trees of modules that have ended, and keeps the helpers for Zeus up to date.
*
* Notes:
* - storm_fx_leafabscission_fixed holds the trees of the modules: [tree, effect preset, intensity, time when it stops or -1, kind,
*   [helper object] or []]. The leaves stop when the helper object is deleted.
* - A tree that is chosen and has a module at once counts once, with the stronger intensity.
*
* Arguments:
* 0: Trees chosen around the players: [tree, kind, time when it stops] for each <ARRAY>
*
* Return Value:
* [tree, effect preset, intensity, kind] for each <ARRAY>
*
* Example:
* [[]] call storm_fx_leafabscission_fnc_getList
*
* Public: No
*/

params ["_active"];

private _list = [];

if ( _active isNotEqualTo [] ) then {
    ([] call FUNC(getSource)) params ["_name", "", "_intensity"];
    private _sent = (round (_intensity / INTENSITY_STEP) * INTENSITY_STEP) max INTENSITY_STEP;
    { _list pushBack [_x select 0, _name, _sent, _x select 1] } forEach _active;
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

_list
