#include "..\script_component.hpp"

// seconds in which an impact throws up dust
#define BURST_TIME 0.2

// a trail has this many times fewer particles once the object has stopped
#define SMOULDER 5

// playSound3D: 5 is the loudest. Lower than the original, because the sounds are those of bullets
#define VOLUME 4
#define PITCH_MIN 0.55
#define PITCH_MAX 0.75
#define HEARING_DISTANCE 250

#define WATER_SOUNDS ["a3\sounds_f\weapons\hits\water_01.wss", "a3\sounds_f\weapons\hits\water_02.wss", "a3\sounds_f\weapons\hits\water_07.wss"]

/*
* Author: Zorn
* Client: an object has arrived. Dust, sound, and then it falls down to where it stays. In the sea it is gone at once.
*
* Arguments:
* 0: Object, one of storm_sfx_debris_objects <HASHMAP>
*
* Return Value:
* None
*
* Example:
* [_entry] call storm_sfx_debris_fnc_hit
*
* Public: No
*/

params ["_entry"];

private _flight = _entry get "flight";
private _impact = _flight get "impact";
private _isWater = _flight get "water";

private _sound = [_flight get "sound", selectRandom WATER_SOUNDS] select _isWater;
if ( _sound isNotEqualTo "" ) then {
    playSound3D [_sound, objNull, false, _impact, VOLUME, PITCH_MIN + random (PITCH_MAX - PITCH_MIN), HEARING_DISTANCE, 0, true];
};

_entry set ["bursts", [[_flight get "dust", [QGVAR(Splash)]] select _isWater, _impact] call FUNC(createSources)];
_entry set ["burstend", CBA_missionTime + BURST_TIME];

if ( _isWater ) exitWith {
    { deleteVehicle _x } forEach (_entry get "sources");
    _entry set ["sources", []];
    deleteVehicle (_entry get "light");
    (_entry get "object") hideObject true;

    // only for the splash
    _entry set ["position", _impact];
    _entry set ["direction", [0, 1, 0]];
    _entry set ["up", [0, 0, 1]];
    _entry set ["depth", 0];
    _entry set ["end", CBA_missionTime + BURST_TIME];
    _entry set ["phase", PHASE_REST];
};

{
    _x setDropInterval (SMOULDER * getNumber (configFile >> "CfgCloudlets" >> (_flight get "trail" select _forEachIndex) >> "interval"));
} forEach (_entry get "sources");

_entry set ["start", CBA_missionTime];
_entry set ["phase", PHASE_FALL];
