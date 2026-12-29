#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: puts out fires whose time is over or that no player is near, lights new ones, and sends the list to all clients when it changes.
* Ends the loop when no storm wants fires.
*
* Notes:
* - storm_sfx_fires_active: [position ASL, kind of fire, end in CBA_missionTime] of every fire
* - Only one preset counts: the one that wants the most fires.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_sfx_fires_fnc_serverTick
*
* Public: No
*/

private _active = GETMGVAR(active,[]);
private _before = _active apply { [_x select 0, _x select 1] };

private _values = createHashMap;
private _count = 0;
{
    _x params ["", "_slotValues", "_intensity"];
    private _wanted = ceil (_intensity * (_slotValues get "maxfires"));
    if ( _wanted > _count ) then { _values = _slotValues; _count = _wanted };
} forEach values GETMGVAR(slots,createHashMap);

if ( _count isEqualTo 0 ) then {
    _active = [];
} else {
    private _radius = _values get "radius";
    private _targets = [] call FUNC(getTargets);
    // further away than new ones start, so a fire doesn't go out when a player takes a few steps
    _active = _active select {
        _x params ["_position", "", "_end"];
        CBA_missionTime < _end && { _targets findIf { _x distance2D _position < _radius * 1.5 } >= 0 }
    };

    {
        private _unit = _x;
        if ( { (_x select 0) distance2D _unit < _radius } count _active >= _count ) then { continue };
        private _kind = FIRE_LOW;
        if ( random 1 < (_values get "largeshare") ) then { _kind = FIRE_HIGH };
        if ( random 1 < (_values get "plantshare") ) then { _kind = FIRE_TREE };
        private _place = [_unit, _targets, _values get "distancemin", _radius, _kind] call FUNC(findPosition);
        if ( _place isEqualTo [] ) then { continue };
        private _life = (_values get "lifemin") + random (((_values get "lifemax") - (_values get "lifemin")) max 0);
        _active pushBack [_place select 0, _place select 1, CBA_missionTime + _life];
    } forEach _targets;
};
GVAR(active) = _active;

private _list = _active apply { [_x select 0, _x select 1] };
if ( _list isNotEqualTo _before ) then {
    if ( _list isEqualTo [] ) then {
        // a late joiner needs nothing
        [QGVAR(fires)] call CBA_fnc_removeGlobalEventJIP;
        [QGVAR(fires), [_list]] call CBA_fnc_globalEvent;
    } else {
        [QGVAR(fires), [_list], QGVAR(fires)] call CBA_fnc_globalEventJIP;
    };
};

if ( _list isNotEqualTo [] || { !isNil QGVAR(slots) } ) exitWith {};

[GVAR(loopHandle)] call CBA_fnc_removePerFrameHandler;
GVAR(loopHandle) = nil;
GVAR(active) = nil;
