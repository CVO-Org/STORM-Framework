#include "..\script_component.hpp"

/*
* Author: Zorn
* Removes the flocks around a place or on the whole map, and can keep new ones away afterwards. Used by the modules, also usable
* in scripts. Can be called on any machine, the server handles it.
*
* Notes:
* - All flocks go that live there or are there right now, also those of storm_fx_avifauna_fnc_addTree.
* - At once, or they fly out of the area and are gone when they are far away. A flock that nobody would see fly goes at once.
* - Afterwards the place can be a zone without birds: the server puts no flock of its own there, and no flock flees to it.
*   A flock that a module or storm_fx_avifauna_fnc_addTree sets later is still allowed.
* - A zone with an object ends when the object is deleted. Every Zeus can see and delete that object. Calling it again with the
*   same object replaces its zone.
*
* Arguments:
* 0: Position, or an object <ARRAY, OBJECT>
* 1: Radius in metres, 0 for the whole map <NUMBER> (default: 0)
* 2: At once. False lets the flocks fly away <BOOL> (default: false)
* 3: Seconds in which no new flock comes. 0: new flocks may come at once. -1: until the mission ends, or until the object
*    is deleted <NUMBER> (default: 0)
* 4: Object, the zone ends when it is deleted <OBJECT> (default: objNull)
*
* Return Value:
* Flocks that go. Always 0 on a machine that isn't the server: it only passes the call on <NUMBER>
*
* Example:
* [getPosASL player, 300, false, 600] call storm_fx_avifauna_fnc_removeFlocks
*
* Public: Yes
*/

params [
    ["_center", [0, 0, 0], [[], objNull]],
    ["_radius", 0, [0]],
    ["_isInstant", false, [false]],
    ["_block", 0, [0]],
    ["_object", objNull, [objNull]]
];

if ( !isServer ) exitWith {
    [QGVAR(removeFlocks), _this] call CBA_fnc_serverEvent;
    0
};
// a module or a script may call it scheduled
if ( canSuspend ) exitWith { [FUNC(removeFlocks), _this] call CBA_fnc_directCall };

if ( _center isEqualType objNull ) then { _center = getPosASL _center };
_radius = _radius max 0;
private _time = CBA_missionTime;

private _count = 0;
{
    if ( _x get "isRemoved" ) then { continue };
    if (
        _radius > 0
        && { (_x get "homePosition") distance2D _center > _radius }
        && { ([_x get "position", _x get "flight", _x get "seed", _time] call FUNC(getPosition)) distance2D _center > _radius }
    ) then { continue };

    // away from the middle. The whole map has none, so every flock takes its own way
    [_x, _isInstant, [[], _center] select (_radius > 0)] call FUNC(deleteFlock);
    _count = _count + 1;
} forEach (values GVAR(record));

// a module that is activated again has one zone
if ( !isNull _object ) then { GVAR(zones) = GVAR(zones) select { !(_object in (_x select 3)) } };
if ( _block isNotEqualTo 0 ) then {
    GVAR(zones) pushBack [_center, _radius, [-1, _time + _block] select (_block > 0), [[_object], []] select (isNull _object)];
    if ( !isNull _object ) then { [[_object]] call FUNC(shareHelper) };
};

INFO_3("Flocks removed: %1 within %2 m of %3",_count,_radius,_center);
_count
