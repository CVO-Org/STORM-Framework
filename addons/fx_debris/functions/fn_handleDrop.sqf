#include "..\script_component.hpp"

// Something can be in the way, most of all of a flat flight. Then it tries other angles, at last also from other directions, and takes
// the one that ends closest
#define ATTEMPTS 10
#define ATTEMPTS_DIRECTION 6
// metres from the position that are close enough
#define CLOSE 5

/*
* Author: Zorn
* Server: handles the request for a single object.
*
* Arguments:
* 0: Position ASL <ARRAY>
* 1: Effect preset <STRING>
* 2: The way that several objects have in common <ARRAY> (default: that of the storm, see storm_sfx_debris_fnc_getAxis)
*
* Return Value:
* None
*
* Example:
* [getPosASL player, "storm_sfx_debris_Rocks"] call storm_sfx_debris_fnc_handleDrop
*
* Public: No
*/

params ["_position", "_name", ["_axis", [] call FUNC(getAxis)]];

private _values = [_name] call FUNC(getValues);
if ( count _values isEqualTo 0 ) exitWith {};

private _best = createHashMap;
private _bestDistance = 1e6;
for "_i" from 1 to ATTEMPTS do {
    private _way = +_axis;
    if ( _i > 1 ) then { _way set [1, random 1] };
    if ( _i > ATTEMPTS_DIRECTION ) then { _way set [0, random 360] };
    private _flight = [_values, _position, _way] call FUNC(aimFlight);
    if !( [_flight] call FUNC(traceFlight) ) then { continue };

    private _distance = (_flight get "impact") distance2D _position;
    if ( _distance < _bestDistance ) then {
        _best = _flight;
        _bestDistance = _distance;
    };
    if ( _bestDistance < CLOSE ) then { break };
};

if ( count _best > 0 ) then { [_best, _values, ""] call FUNC(launch) };
