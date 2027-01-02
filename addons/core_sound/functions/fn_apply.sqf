#include "..\script_component.hpp"

// seconds between two checks of a timer
#define TICK 0.5

/*
* Author: Zorn
* onApply of the effect "sound": creates the timer of a slot, and the helper object for 3D sounds. If the slot already plays the
* preset, both stay, and a sound that is playing goes on.
*
* Notes:
* - storm_core_sound_slots holds slot ID -> HashMap with the values of the slot.
*
* Arguments:
* 0: Slot ID <STRING>
* 1: Effect preset <STRING>
* 2: Intensity right now <NUMBER>
* 3: Target intensity <NUMBER>
* 4: Remaining duration of the transition in seconds <NUMBER>
*
* Return Value:
* None
*
* Example:
* ["sound_storm_fx_wind_WindLong", "storm_fx_wind_WindLong", 0, 1, 600] call storm_core_sound_fnc_apply
*
* Public: No
*/

params ["_slot", "_name", "_intensity", "", "_remaining"];

private _current = GETMGVAR(slots,createHashMap) getOrDefault [_slot, createHashMap];
if ( (_current getOrDefault ["name", ""]) isEqualTo _name ) exitWith { [_slot, _name, _intensity] call FUNC(update) };

// another preset takes over the slot
if ( count _current > 0 ) then { [_slot] call FUNC(remove) };

// a preset in a mission may leave out values: start with a copy of the base class, then overwrite it
private _preset = +(["CfgStorm_EffectPresets", QGVAR(base)] call EFUNC(core,loadClass));
_preset merge [["CfgStorm_EffectPresets", _name] call EFUNC(core,getPreset), true];

private _sounds = (_preset get "sounds") select {
    private _exists = isClass (missionConfigFile >> "CfgSounds" >> _x) || { isClass (configFile >> "CfgSounds" >> _x) };
    if ( !_exists ) then {
        ERROR_2("Effect preset '%1': there is no class '%2' in CfgSounds of the mission or any loaded mod",_name,_x);
    };
    _exists
};
if ( _sounds isEqualTo [] ) exitWith { WARNING_1("Effect preset '%1' has no sound to play",_name) };

// During a transition the first sound comes after a pause, so a storm doesn't begin with a bang.
// Without a transition the storm is already there, for example for a late joiner: the first sound comes at once
private _ambience = (_preset get "type") == "ambience";
private _pauseStart = [-1e6, CBA_missionTime] select (_remaining > 0);

if ( isNil QGVAR(slots) ) then { GVAR(slots) = createHashMap };
GVAR(slots) set [_slot, createHashMapFromArray [
    ["name",       _name],
    ["preset",     _preset],
    ["intensity",  _intensity],

    ["sounds",     _sounds],
    ["queue",      []],

    ["ambience",   _ambience],

    // 3D
    ["helper",     if ( _ambience ) then { objNull } else { "Helper_Base_F" createVehicleLocal [0, 0, 0] }],
    ["source",     objNull],
    ["nextSearch", 0],

    ["pauseStart", _pauseStart],
    ["variation",  1],

    // 2D: IDs of the sounds that are playing, time of the next one
    ["playing",    []],
    ["next",       CBA_missionTime],

    ["handle",     [FUNC(tick), TICK, _slot] call CBA_fnc_addPerFrameHandler]
]];

[_slot] call FUNC(tick);
