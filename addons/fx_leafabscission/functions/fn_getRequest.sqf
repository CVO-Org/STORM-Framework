#include "..\script_component.hpp"

/*
* Author: Zorn
* Server, in every run of the loop: what the leaves want right now. Looks for lost helpers first: the leaves of those trees stop.
*
* Notes:
* - storm_fx_leafabscission_blocked holds the trees whose helper a Zeus deleted: their position as text -> true. No storm and no
*   background chooses them, until a storm ends or nothing wants leaves any more.
* - In fog the radius ends where the sight ends. Then there is a second place upwind of it: nobody sees those trees, but the wind carries
*   their leaves past the player.
*
* Arguments:
* 0: Units the trees are chosen around <ARRAY>
* 1: How far one can see in metres <NUMBER> (default: the worst sight of these units)
* 2: Wind <ARRAY> (default: the current wind)
*
* Return Value:
* Request, see storm_core_placement_fnc_selectPlaces. Empty if nothing wants leaves <HASHMAP>
*
* Example:
* [[player]] call storm_fx_leafabscission_fnc_getRequest
*
* Public: No
*/

params ["_targets", "_visibility", ["_wind", wind]];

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
    if ( !isNil QGVAR(fixed) ) then { GVAR(fixed) = GVAR(fixed) select { !((str getPosWorld (_x select 0)) in _lost) } };
};

private _source = [] call FUNC(getSource);
if ( _source isEqualTo [] ) exitWith { createHashMap };
_source params ["", "_values", "_intensity"];

if ( isNil "_visibility" ) then {
    // the one in the densest fog: a pilot above it must not bring back the trees that nobody on the ground can see
    _visibility = 20000;
    { _visibility = _visibility min ([(getPosASL _x) select 2] call EFUNC(core,getVisibility)) } forEach _targets;
};

private _radiusMax = _values get "radiusmax";
private _radius = linearConversion [0, 1, _intensity, _values get "radiusmin", _radiusMax, true];
// trees that drop leaves already stay when a gust is over and the radius gets smaller
private _margin = (_radiusMax / _radius) max 1;
private _upwind = [];
if ( _visibility < _radius ) then {
    _radius = _radius min (_visibility max FOG_RADIUS_MIN);
    _margin = FOG_MARGIN;
    private _flat = [_wind select 0, _wind select 1, 0];
    if ( vectorMagnitude _flat >= UPWIND_WIND ) then {
        _upwind = [[(vectorNormalized _flat) vectorMultiply (-UPWIND_SHIFT * _radius), UPWIND_SIZE * _radius]];
    };
};

createHashMapFromArray [
    ["count",       _intensity * (_values get "maxtrees")],
    ["loneShare",   LONE_SHARE],
    ["radius",      _radius],
    ["areas",       [[[0, 0, 0], _radius]] + _upwind],
    ["distanceMin", _values get "distancemin"],
    ["lifeMin",     _values get "lifemin"],
    ["lifeMax",     _values get "lifemax"],
    ["margin",      _margin]
]
