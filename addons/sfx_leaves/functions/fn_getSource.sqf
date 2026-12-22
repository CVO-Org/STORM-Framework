#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: decides which preset picks the trees right now. Both layers can want leaves at once: the storm through its slot,
* and the background setting through the wind. The strongest counts, nothing is added up: the one with the most trees.
*
* Arguments:
* None
*
* Return Value:
* [effect preset, values, intensity], empty if nothing wants leaves <ARRAY>
*
* Example:
* [] call storm_sfx_leaves_fnc_getSource
*
* Public: No
*/

private _sources = values GETMGVAR(slots,createHashMap);

private _background = GETMGVAR(set_background,"");
if ( _background isNotEqualTo "" ) then {
    private _values = [_background] call FUNC(getValues);
    if ( count _values > 0 ) then {
        private _intensity = [_values] call FUNC(getWindIntensity);
        _sources pushBack [_background, _values, _intensity];
    };
};

private _best = [];
private _bestTrees = 0;
{
    _x params ["", "_values", "_intensity"];
    private _trees = _intensity * (_values get "maxtrees");
    if ( _trees > _bestTrees ) then {
        _best = _x;
        _bestTrees = _trees;
    };
} forEach _sources;

_best
