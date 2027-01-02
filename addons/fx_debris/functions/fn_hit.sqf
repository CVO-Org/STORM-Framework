#include "..\script_component.hpp"

// brightest light of an object on the ground. The bright one of its flight would turn the dust into a white wall at night
#define GLOW_GROUND 1.5

// a trail has this many times fewer particles once the object has stopped
#define SMOULDER 5

// playSound3D: 5 is the loudest. Lower than the original, because the sounds are those of bullets
#define VOLUME 4
#define PITCH_MIN 0.55
#define PITCH_MAX 0.75

// the same for small objects. Their sounds are recordings of hail, so the pitch stays about the same
#define VOLUME_SMALL 1.5
#define PITCH_MIN_SMALL 0.8
#define PITCH_MAX_SMALL 1.15

#define SPEED_OF_SOUND 343

// metres for each unit of "shake" in which the ground shakes
#define SHAKE_DISTANCE 100
#define SHAKE_TIME 2
#define SHAKE_FREQUENCY 15

// metres above the impact, so the ground is lit too
#define FLASH_HEIGHT 3

#define WATER_SOUNDS ["a3\sounds_f\weapons\hits\water_01.wss", "a3\sounds_f\weapons\hits\water_02.wss", "a3\sounds_f\weapons\hits\water_07.wss"]

/*
* Author: Zorn
* Client: an object has arrived. Dust, a flash, sound, and then it falls down to where it stays. It is gone at once in the sea, or if it
* breaks up in the air ("vanishes" in the flight).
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
    private _size = _flight get "size";
    ([
        [VOLUME, PITCH_MIN, PITCH_MAX],
        [VOLUME_SMALL, PITCH_MIN_SMALL, PITCH_MAX_SMALL]
    ] select (_size > 0 && { _size < SMALL_SIZE })) params ["_volume", "_pitchMin", "_pitchMax"];
    private _pitch = _pitchMin + random (_pitchMax - _pitchMin);
    // the flash is seen first, then the bang arrives
    private _delay = ((AGLToASL positionCameraToWorld [0, 0, 0]) vectorDistance _impact) / SPEED_OF_SOUND;
    [{ playSound3D _this }, [_sound, objNull, false, _impact, _volume, _pitch, _flight get "hearingdistance", 0, true], _delay] call CBA_fnc_waitAndExecute;
};

deleteVehicle (_entry get "bursts");
_entry set ["bursts", [[_flight get "dust", [QGVAR(Splash)]] select _isWater, _impact] call FUNC(createSources)];
_entry set ["burstend", CBA_missionTime + BURST_TIME];

private _shake = _flight get "shake";
if ( _shake > 0 ) then {
    private _part = 1 - ((AGLToASL positionCameraToWorld [0, 0, 0]) vectorDistance _impact) / (_shake * SHAKE_DISTANCE);
    if ( _part > 0 ) then { addCamShake [_shake * _part, SHAKE_TIME, SHAKE_FREQUENCY] };
};

private _brightness = _flight get "flash";
if ( _brightness > 0 ) then {
    private _flash = "#lightpoint" createVehicleLocal [0, 0, 0];
    _flash setPosASL (_impact vectorAdd [0, 0, FLASH_HEIGHT]);
    _flash setLightDayLight true;
    _flash setLightColor [1, 0.8, 0.5];
    _flash setLightAmbient [0.1, 0.08, 0.05];
    _flash setLightBrightness _brightness;
    _entry set ["flash", _flash];
    _entry set ["flashend", CBA_missionTime + FLASH_TIME];
};

if ( _isWater || { _flight getOrDefault ["vanishes", false] } ) exitWith {
    deleteVehicle (_entry get "sources");
    _entry set ["sources", []];
    deleteVehicle (_entry get "light");
    (_entry get "object") hideObject true;

    // only for the splash or the fireball, and the flash
    _entry set ["position", _impact];
    _entry set ["direction", [0, 1, 0]];
    _entry set ["up", [0, 0, 1]];
    _entry set ["depth", 0];
    _entry set ["end", CBA_missionTime + ([BURST_TIME, FLASH_TIME] select (_brightness > 0))];
    _entry set ["phase", PHASE_REST];
};

{
    _x setDropInterval (SMOULDER * getNumber (configFile >> "CfgCloudlets" >> (_flight get "trail" select _forEachIndex) >> "interval"));
} forEach (_entry get "sources");

private _light = _entry get "light";
if ( !isNull _light ) then { _light setLightBrightness ((_flight get "glow") min GLOW_GROUND) };

_entry set ["start", CBA_missionTime];
_entry set ["phase", PHASE_FALL];
