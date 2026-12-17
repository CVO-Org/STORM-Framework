#include "..\script_component.hpp"

/*
* Author: Zorn
* onApply of the effect "particle": creates the particle sources of a slot. A slot that already shows the preset stays.
*
* Arguments:
* 0: Slot ID <STRING>
* 1: Effect preset <STRING>
* 2: Intensity right now <NUMBER>
*
* Return Value:
* None
*
* Example:
* ["particle_storm_fx_particle_Snow", "storm_fx_particle_Snow", 0, 1, 600] call storm_fx_particle_fnc_apply
*
* Public: No
*/

params ["_slot", "_name", "_intensity"];

private _current = GETMGVAR(sources,createHashMap) getOrDefault [_slot, []];
if ( _current param [0, ""] isEqualTo _name ) exitWith { [_slot, _name, _intensity] call FUNC(update) };

// another preset takes over the slot
if ( _current isNotEqualTo [] ) then { [_slot] call FUNC(remove) };

// a preset in a mission may leave out values: start with a copy of the base class, then overwrite it
private _preset = +(["CfgStorm_EffectPresets", QGVAR(base)] call EFUNC(core,loadClass));
_preset merge [["CfgStorm_EffectPresets", _name] call EFUNC(core,getPreset), true];

// the game stops with a popup if setParticleClass gets an unknown class
private _cloudlet = _preset getOrDefault ["cloudlet", ""];
if !( isClass (configFile >> "CfgCloudlets" >> _cloudlet) ) exitWith {
    ERROR_2("Effect preset '%1': there is no class '%2' in CfgCloudlets of any loaded mod",_name,_cloudlet);
};

// [source, place, since when it is there, how long it stays]
private _sources = [];
for "_i" from 1 to ((_preset get "sources") max 1) do {
    private _source = "#particlesource" createVehicleLocal [0, 0, 0];
    _source setParticleClass _cloudlet;
    _sources pushBack [_source, [], 0, -1];
};

if ( isNil QGVAR(sources) ) then {
    GVAR(sources) = createHashMap;
    GVAR(moveHandle)  = [FUNC(moveSources)] call CBA_fnc_addPerFrameHandler;
    GVAR(adaptHandle) = [{ [diag_fps] call FUNC(adaptAmount) }, 1] call CBA_fnc_addPerFrameHandler;
};
GVAR(sources) set [_slot, [_name, _preset, _sources]];

// in the same frame, so nothing is dropped at the wrong place or with the interval of the class
[] call FUNC(moveSources);
[_slot, _name, _intensity] call FUNC(update);
