#include "..\script_component.hpp"

/*
* Author: Zorn
* Creates particle sources that don't drop anything at the right place yet: storm_fx_particle_fnc_moveSources and
* storm_fx_particle_fnc_update have to follow in the same frame.
*
* Arguments:
* 0: Class in CfgCloudlets <STRING>
* 1: How many <NUMBER>
*
* Return Value:
* Sources: [source, place, since when it is there, how long it stays, last model, time of the next one, between two gusts] <ARRAY>
*
* Example:
* ["storm_fx_particle_Snow", 1] call storm_fx_particle_fnc_createSources
*
* Public: No
*/

params ["_cloudlet", "_count"];

private _sources = [];
for "_i" from 1 to (_count max 1) do {
    private _source = "#particlesource" createVehicleLocal [0, 0, 0];
    _source setParticleClass _cloudlet;
    _sources pushBack [_source, [], 0, -1, [_source, _cloudlet] call FUNC(alignSource), 0, false, []];
};

_sources
