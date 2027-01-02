#include "..\script_component.hpp"

/*
* Author: Zorn
* The timer of a slot, twice per second. 2D sounds overlap and start in a fixed interval. For 3D sounds it plays the next sound once the last one has ended and the pause is over.
* The pause is compared with the intensity of this moment, so it gets shorter while a storm builds up.
*
* Arguments:
* 0: Slot ID <STRING>
*
* Return Value:
* None
*
* Example:
* ["sound_storm_fx_wind_WindLong"] call storm_core_sound_fnc_tick
*
* Public: No
*/

params ["_slot"];

private _data = GVAR(slots) get _slot;

if ( _data get "ambience" ) exitWith {
    if ( CBA_missionTime >= (_data get "next") ) then { [_slot] call FUNC(playAmbience) };
};

// the game deletes the source of a sound when it has ended
if ( !isNull (_data get "source") ) exitWith { _data set ["pauseStart", CBA_missionTime] };

private _preset = _data get "preset";
// silent in weaker wind. Once it gets stronger, the first sound waits for a pause too
if ( (_data get "intensity") <= (_preset get "intensitystart") ) exitWith { _data set ["pauseStart", CBA_missionTime] };

private _intensity = (_data get "intensity") * (_data get "variation");
if ( _intensity <= 0 ) exitWith {};

private _pause = [_preset, _intensity] call FUNC(getPause);
if ( CBA_missionTime < (_data get "pauseStart") + _pause ) exitWith {};

[_slot] call FUNC(play);
