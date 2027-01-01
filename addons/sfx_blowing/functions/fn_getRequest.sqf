#include "..\script_component.hpp"

/*
* Author: Zorn
* Server, in every run of the loop: how many spots of streamers or plumes are wanted right now, and where.
*
* Notes:
* - Only one preset of each effect counts: the one that wants the most spots. So from the streamers of a sandstorm to those of a snowstorm, it
*   changes halfway.
* - In dense fog, spots far away cost performance and nobody sees them. The radius ends where the sight ends, and there are fewer
*   spots in the same proportion, like the particles of storm_fx_particle_fnc_getReach.
*
* Arguments:
* 0: Units the spots are picked around <ARRAY>
* 1: Effect, "blowing" or "plumes" <STRING>
* 2: How far one can see in metres <NUMBER> (default: the worst sight of these units)
*
* Return Value:
* Request, see storm_core_placement_fnc_selectPlaces. The keys from "preset" on are for storm_sfx_blowing_fnc_findPlaces. Empty if
* nothing is wanted, then all spots go at once <HASHMAP>
*
* Example:
* [[player], "blowing"] call storm_sfx_blowing_fnc_getRequest
*
* Public: No
*/

params ["_targets", "_effect", "_visibility"];

private _name = "";
private _values = createHashMap;
private _count = 0;
{
    _x params ["_slotName", "_slotValues", "_intensity"];
    private _wanted = _intensity * (_slotValues get "spots");
    if ( _wanted > _count ) then { _name = _slotName; _values = _slotValues; _count = _wanted };
} forEach ([_effect] call FUNC(getSlots));

if ( _count <= 0 ) exitWith { createHashMap };

if ( isNil "_visibility" ) then {
    // a pilot above the fog must not bring back the spots that nobody on the ground can see
    _visibility = 20000;
    { _visibility = _visibility min ([(getPosASL _x) select 2] call EFUNC(core,getVisibility)) } forEach _targets;
};
private _radius = _values get "radius";
private _reach = _radius min (_visibility max FOG_RADIUS_MIN);

private _cloudlet = configFile >> "CfgCloudlets" >> _values get "cloudlet";

// kinds of cloud with their shares, for selectRandomWeighted. Without any, the preset itself is the only one
private _kinds = [];
{ _kinds append [[_x, [_name, _x] call FUNC(getValues)], _y getOrDefault ["share", 1]] } forEach (_values getOrDefault ["kinds", createHashMap]);
if ( _kinds isEqualTo [] ) then { _kinds = [["", _values], 1] };

createHashMapFromArray [
    ["count",       _count * _reach / _radius],
    ["stepMax",     STEP_MAX],
    ["radius",      _reach],
    ["groupRadius", _reach * GROUP_SHARE],
    ["distanceMin", 0],
    ["lifeMin",     _values get "lifemin"],
    ["lifeMax",     _values get "lifemax"],
    ["leadTime",    [LEAD_TIME, LEAD_TIME_PLUMES] select (_effect == EFFECT_PLUMES)],

    ["preset",      _name],
    ["effect",      _effect],
    ["kinds",       _kinds],
    ["windTime",    _values get "windtime"],
    ["life",        getNumber (_cloudlet >> "lifeTime") + getNumber (_cloudlet >> "lifeTimeVar")]
]
