#include "..\script_component.hpp"

// seconds until the next try while the layer is silent
#define RETRY 1

/*
* Author: Zorn
* Starts the next section of a 2D layer. It fades in while the last one fades out.
*
* Notes:
* - The volume of a sound can't be changed while it plays. Each section therefore gets the one for its middle.
*
* Arguments:
* 0: Slot ID <STRING>
*
* Return Value:
* None
*
* Example:
* ["sound_storm_fx_wind_AmbienceWind"] call storm_core_sound_fnc_playAmbience
*
* Public: No
*/

params ["_slot"];

private _data = GVAR(slots) get _slot;
private _preset = _data get "preset";
private _interval = _preset get "interval";

private _intensity = _data get "intensity";
private _state = missionNamespace getVariable [QEGVAR(core,state), createHashMap];
if ( _slot in (_state getOrDefault ["slots", createHashMap]) ) then {
    _intensity = ([_state, _slot, CBA_missionTime + _interval / 2] call EFUNC(core,getIntensity)) min ([_preset] call EFUNC(core,getSignalIntensity));
};

private _inside = [[] call EFUNC(core,getFollowObject)] call FUNC(getInside);
private _volume = [_preset, _intensity, _inside] call FUNC(getVolume);
if ( _volume <= 0 ) exitWith { _data set ["next", CBA_missionTime + RETRY] };

private _playing = (_data get "playing") select { soundParams _x isNotEqualTo [] };
_playing pushBack (playSoundUI [[_data] call FUNC(nextSound), _volume, 1, true]);

_data set ["playing", _playing];
_data set ["next", CBA_missionTime + _interval];
