#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: a flock takes off. One bird warns, and a moment later the wings of all are heard. The flight itself needs nothing
* from here: the calls follow the flock by its value, see storm_fx_avifauna_fnc_slot.
*
* Notes:
* - The bird that warns calls when a flock flees, not when it flies home, moves calmly or comes back from far away.
* - The more birds, the louder the wings.
* - Returns what it plays for the tests.
*
* Arguments:
* 0: Name of the flock in the namespace <STRING>
* 1: Its value, see storm_fx_avifauna_fnc_publish <ARRAY>
* 2: Only work it out: play nothing <BOOL> (default: false)
*
* Return Value:
* [call of the one that warns or "", sound of the wings, seconds until the wings], empty if nothing is heard here <ARRAY>
*
* Example:
* [_name, _value] call storm_fx_avifauna_fnc_showTakeOff
*
* Public: No
*/

params ["_name", "_value", ["_isTest", false]];

if ( !_isTest && { !hasInterface || { GETMGVAR(set_volume,1) <= 0 } } ) exitWith { [] };

_value params FLOCK_PARAMS;
_flight params ["_pattern", "_from", "", "_timeStart"];
// a flock that comes from far away, or circles, doesn't take off anywhere
if ( _pattern in ["arrive", "circle"] ) exitWith { [] };

private _config = [] call FUNC(getConfig);
private _species = _config get "species" get toLowerANSI (_config get "kinds" get _kind get "species");
private _distance = _species get "distance";
if ( !_isTest && { (AGLToASL positionCameraToWorld [0, 0, 0]) distance _from > _distance } ) exitWith { [] };

private _sounds = _species get "sounds";
private _volume = (_species get "volume") * GETMGVAR(set_volume,1);

private _sentinel = "";
if ( !(_pattern in ["home", "move"]) ) then {
    private _files = _sounds get "caw";
    _sentinel = _files select ((_seed + _revision) mod count _files);
    if ( !_isTest ) then {
        private _pitch = linearConversion [0, 1, _seed random 1, _species get "pitchmin", _species get "pitchmax"];
        playSound3D [_sentinel, objNull, false, _from, _volume * (_species get "volumesentinel"), _pitch, _distance, 0, true];
    };
};

private _files = _sounds get "takeoff";
private _wings = _files select ((_seed + _revision) mod count _files);
private _delay = (_timeStart - CBA_missionTime) max 0;
if ( !_isTest ) then {
    [{
        playSound3D _this;
    }, [
        _wings, objNull, false, _from,
        _volume * (_species get "volumewings") * linearConversion [2, 12, _count, 0.5, 1, true],
        1, _species get "distancewings", 0, true
    ], _delay] call CBA_fnc_waitAndExecute;
};

[_sentinel, _wings, _delay]
