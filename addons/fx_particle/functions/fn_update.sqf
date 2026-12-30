#include "..\script_component.hpp"

// sources of a slot while the player is in a building, each at a place of its own
#define SOURCES_INSIDE 8
// the radius only changes if it is different by this part. The fog changes all the time during a storm
#define REACH_STEP 0.05

/*
* Author: Zorn
* onUpdate of the effect "particle": sets how many particles the sources of a slot drop, and changes
* between the particles for the day, for the night and for the inside of a building.
* In dense fog, the particles start closer to the player and there are fewer, see storm_fx_particle_fnc_getReach.
* Runs every second, so a change of the client setting needs no handler of its own.
*
* Arguments:
* 0: Slot ID <STRING>
* 1: Effect preset <STRING>
* 2: Current intensity <NUMBER>
*
* Return Value:
* None
*
* Example:
* ["particle_storm_fx_particle_Snow", "storm_fx_particle_Snow", 0.5] call storm_fx_particle_fnc_update
*
* Public: No
*/

params ["_slot", "", "_intensity"];

// no source if the preset names an unknown cloudlet
private _current = GETMGVAR(sources,createHashMap) getOrDefault [_slot, []];
if ( _current isEqualTo [] ) exitWith {};

_current params ["", "_preset", "_sources", "_wasNight", "_wasInside", "_circle"];

private _object = [] call EFUNC(core,getFollowObject);

// particles go through roofs and walls
private _inside = isClass (configFile >> "CfgCloudlets" >> _preset get "cloudletinside") && { [_object] call FUNC(isInside) };
private _night = !_inside && { sunOrMoon < 0.5 && { isClass (configFile >> "CfgCloudlets" >> _preset get "cloudletnight") } };

private _cloudlet = _preset get (if ( _inside ) then { "cloudletinside" } else { ["cloudlet", "cloudletnight"] select _night });
_current set [3, _night];
_current set [4, _inside];

if ( _inside isNotEqualTo _wasInside ) then {
    // another number of sources
    { deleteVehicle (_x select 0) } forEach _sources;
    _sources = [_cloudlet, [_preset get "sources", SOURCES_INSIDE] select _inside] call FUNC(createSources);
    _current set [2, _sources];
    _circle = -1;
    [] call FUNC(moveSources);
} else {
    if ( _night isNotEqualTo _wasNight ) then {
        {
            _x params ["_source"];
            _source setParticleClass _cloudlet;
            _x set [4, [_source, _cloudlet, -1, _x select 7] call FUNC(alignSource)];
        } forEach _sources;
        _circle = -1;
    };
};

// in a building they have places of their own, close to it
private _share = 1;
if ( !_inside && { !isNull _object } ) then {
    ([_preset, _cloudlet, [(getPosASL _object) select 2] call EFUNC(core,getVisibility)] call FUNC(getReach)) params ["_reach", "_part"];
    _share = _part;
    if ( _reach <= 0 ) exitWith {};
    if ( _preset get "holdtime" > 0 ) exitWith { _preset set ["reach", _reach] };

    // -1: that of the class
    private _now = [_circle, _reach / _part] select (_circle < 0);
    if ( abs (_reach - _now) > REACH_STEP * _now ) then {
        { (_x select 0) setParticleCircle [_reach, [0, 0, 0]] } forEach _sources;
        _circle = _reach;
    };
};
_current set [5, _circle];

private _interval = _preset get "interval";
if ( _night && { _preset get "intervalnight" > 0 } ) then { _interval = _preset get "intervalnight" };

// all sources together drop as many as a single one would
_interval = ([_interval, _share * ([_preset, _intensity, _object] call FUNC(getAmount))] call FUNC(getInterval)) * count _sources;
{ (_x select 0) setDropInterval ([_interval, 0] select (_x select 6)) } forEach _sources;
// storm_fx_particle_fnc_moveSources starts and stops the gusts with it
_current set [6, _interval];
_current set [7, _intensity];
