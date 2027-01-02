#include "..\script_component.hpp"

// more than one, because units, vehicles and other debris can be in front of the surface
#define RESULTS 10

/*
* Author: Zorn
* Finds the first surface on a line that stops an object: the ground, the sea, buildings and trunks. Not units and vehicles, and
* not the debris itself.
*
* Arguments:
* 0: Start ASL <ARRAY>
* 1: End ASL <ARRAY>
*
* Return Value:
* [position ASL, normal, is the sea, object or objNull], [] if there is nothing <ARRAY>
*
* Example:
* [eyePos player, eyePos player vectorAdd [0, 0, -5]] call storm_sfx_debris_fnc_traceLine
*
* Public: No
*/

params ["_from", "_to"];

// GEOM: crowns of trees and bushes let everything through
private _hits = lineIntersectsSurfaces [_from, _to, objNull, objNull, true, RESULTS, "GEOM", "FIRE"];
private _index = _hits findIf {
    private _object = [_x select 3, _x select 2] select (isNull (_x select 3));
    isNull _object || { !(_object isKindOf "AllVehicles") && { !(_object getVariable [QGVAR(isDebris), false]) } }
};
private _result = [];
if ( _index > -1 ) then {
    (_hits select _index) params ["_position", "_normal", "_part", "_parent"];
    _result = [_position, _normal, false, [_parent, _part] select (isNull _parent)];
};

// the command goes through the sea
private _top = _from select 2;
private _bottom = _to select 2;
if ( _top > 0 && { _bottom <= 0 } && { _result isEqualTo [] || { (_result select 0 select 2) < 0 } } ) then {
    private _surface = _from vectorAdd ((_to vectorDiff _from) vectorMultiply (_top / (_top - _bottom)));
    if ( surfaceIsWater _surface ) then { _result = [_surface, [0, 0, 1], true, objNull] };
};

_result
