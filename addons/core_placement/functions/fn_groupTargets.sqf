#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: puts units that are close to each other into groups: the first remaining unit, everyone within radius of it, and so on.
* The groups are formed the same way every time (by the hash of the units, not by chance or by their order).
*
* Arguments:
* 0: Units <ARRAY>
* 1: Radius in metres <NUMBER>
*
* Return Value:
* [leader, members] for each group. The leader is one of the members <ARRAY>
*
* Example:
* [[] call storm_core_placement_fnc_getTargets, 80] call storm_core_placement_fnc_groupTargets
*
* Public: No
*/

params ["_targets", "_radius"];

private _rest = [_targets, [], { hashValue _x }] call BIS_fnc_sortBy;
private _groups = [];
while { _rest isNotEqualTo [] } do {
    private _leader = _rest select 0;
    private _members = _rest select { _x distance2D _leader <= _radius };
    _rest = _rest - _members;
    _groups pushBack [_leader, _members];
};

_groups
