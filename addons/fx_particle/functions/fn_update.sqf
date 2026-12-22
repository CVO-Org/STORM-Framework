#include "..\script_component.hpp"

/*
* Author: Zorn
* onUpdate of the effect "particle": sets how many particles the sources of a slot drop, and changes
* between the particles for the day and for the night.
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

_current params ["", "_preset", "_sources", ["_wasNight", false]];

private _night = sunOrMoon < 0.5 && { isClass (configFile >> "CfgCloudlets" >> _preset get "cloudletnight") };
if ( _night isNotEqualTo _wasNight ) then {
    private _cloudlet = _preset get (["cloudlet", "cloudletnight"] select _night);
    { (_x select 0) setParticleClass _cloudlet } forEach _sources;
    _current set [3, _night];
};

private _interval = _preset get "interval";
if ( _night && { _preset get "intervalnight" > 0 } ) then { _interval = _preset get "intervalnight" };

// all sources together drop as many as a single one would
_interval = ([_interval, _intensity] call FUNC(getInterval)) * count _sources;
{ (_x select 0) setDropInterval _interval } forEach _sources;
