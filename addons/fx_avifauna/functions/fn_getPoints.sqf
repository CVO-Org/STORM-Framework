#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns how many points of fright a noise has for birds at a place, by the distance and the cause, and what it was for them.
* 0 points when they don't notice it.
*
* Notes:
* - The causes, their distances and points are in CfgStorm_Avifauna >> Causes. "Sensitivity" multiplies both.
* - A cause with farDistance has fewer points from there on.
* - With a direction the noise is a shot: birds that the bullet passes within the distance of the cause "bullet", up to its
*   range from the muzzle, get the points of that one, also when the shooter is far away.
*
* Arguments:
* 0: Position ASL of the birds <ARRAY>
* 1: Position ASL of the noise <ARRAY>
* 2: Cause, a class of CfgStorm_Avifauna >> Causes in lower case <STRING>
* 3: Direction of a shot as a vector of length 1 <ARRAY> (default: none)
* 4: "Sensitivity" <NUMBER> (default: 1)
*
* Return Value:
* [points, what it was: the cause, "farshot" for a shot beyond farDistance, or "bullet" for a shot that passes close] <ARRAY>
*
* Example:
* [_perch, getPosASL player, "shot"] call storm_fx_avifauna_fnc_getPoints
*
* Public: No
*/

params ["_place", "_source", "_cause", ["_direction", []], ["_sensitivity", 1]];

private _causes = ([] call FUNC(getConfig)) get "causes";
private _config = _causes get _cause;
if ( isNil "_config" ) exitWith { [0, _cause] };

private _points = 0;
private _label = _cause;
private _gap = _place distance _source;
if ( _gap <= (_config get "distance") * _sensitivity ) then {
    _points = _config get "points";
    if ( "fardistance" in _config && { _gap > (_config get "fardistance") * _sensitivity } ) then {
        _points = _config get "farpoints";
        _label = "far" + _cause;
    };
};

if ( _direction isNotEqualTo [] ) then {
    private _bullet = _causes get "bullet";
    // how far along the line of fire the birds are, and how far beside it
    private _along = (_place vectorDiff _source) vectorDotProduct _direction;
    if (
        _along > 0
        && { _along < _bullet get "range" }
        && { _place distance (_source vectorAdd (_direction vectorMultiply _along)) <= (_bullet get "distance") * _sensitivity }
    ) then {
        _points = _points max (_bullet get "points");
        _label = "bullet";
    };
};

[_points * _sensitivity, _label]
