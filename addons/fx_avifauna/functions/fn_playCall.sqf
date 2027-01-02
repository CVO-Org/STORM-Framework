#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: plays one call of a flock, where the flock is right now. Which sound it is comes from the seed of the flock and the
* number of the slot, so it is the same on every machine. The sound itself stays on this machine.
*
* Notes:
* - Every flock has its own voice: a pitch from its seed. In a pair the second bird answers a little higher.
* - Returns what it played for the tests.
*
* Arguments:
* 0: Name of the flock in the namespace <STRING>
* 1: Number of the slot <NUMBER>
* 2: Only work it out: play nothing <BOOL> (default: false)
*
* Return Value:
* [file, position ASL, pitch], empty if the flock is gone <ARRAY>
*
* Example:
* ["flock_1", floor (CBA_missionTime / 4)] call storm_fx_avifauna_fnc_playCall
*
* Public: No
*/

params ["_name", "_slot", ["_isTest", false]];

private _value = GETMGVAR(flocks,objNull) getVariable _name;
if ( isNil "_value" ) exitWith { [] };
_value params FLOCK_PARAMS;

private _config = [] call FUNC(getConfig);
private _kindConfig = _config get "kinds" get _kind;
private _species = _config get "species" get toLowerANSI (_kindConfig get "species");

// one of the sets of sounds of the mood, then one of its files
private _sets = _kindConfig get "moods" get _mood get "sounds";
private _set = _sets select ((floor (([_seed, _slot, DRAW_SOUND] call FUNC(draw)) * count _sets)) min (count _sets - 1));
private _files = _species get "sounds" get toLowerANSI _set;
private _file = _files select ((floor (([_seed, _slot, DRAW_FILE] call FUNC(draw)) * count _files)) min (count _files - 1));

private _pitch = linearConversion [0, 1, _seed random 1, _species get "pitchmin", _species get "pitchmax"];
if ( _count isEqualTo 2 && { ([_seed, _slot, DRAW_VOICE] call FUNC(draw)) > 0.5 } ) then {
    _pitch = _pitch + (_species get "pitchanswer");
};

private _place = [_position, _flight, _seed] call FUNC(getPosition);
if ( !_isTest ) then {
    playSound3D [_file, objNull, false, _place, (_species get "volume") * GETMGVAR(set_volume,1), _pitch, _species get "distance", 0, true];
};

[_file, _place, _pitch]
