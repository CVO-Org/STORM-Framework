#include "..\script_component.hpp"

/*
* Author: Zorn
* Server, in every run of the loop: how many fires are wanted right now, and where.
*
* Notes:
* - Only one preset counts: the one that wants the most fires.
*
* Arguments:
* None
*
* Return Value:
* Request, see storm_core_placement_fnc_selectPlaces. plantShare and largeShare are for storm_sfx_fires_fnc_findPlaces. Empty if no
* fires are wanted, then all of them go out at once <HASHMAP>
*
* Example:
* [] call storm_sfx_fires_fnc_getRequest
*
* Public: No
*/

private _values = createHashMap;
private _count = 0;
{
    _y params ["", "_slotValues", "_intensity"];
    private _wanted = ceil (_intensity * (_slotValues get "maxfires"));
    if ( _wanted > _count ) then { _values = _slotValues; _count = _wanted };
} forEach GETMGVAR(slots,createHashMap);

if ( _count isEqualTo 0 ) exitWith { createHashMap };

private _radius = _values get "radius";
createHashMapFromArray [
    ["count",       _count],
    ["loneShare",   1],
    ["stepMax",     1],
    ["radius",      _radius],
    ["groupRadius", _radius * GROUP_SHARE],
    ["distanceMin", _values get "distancemin"],
    ["lifeMin",     _values get "lifemin"],
    ["lifeMax",     _values get "lifemax"],
    ["margin",      MARGIN],

    ["plantShare",  _values get "plantshare"],
    ["largeShare",  _values get "largeshare"]
]
