#include "..\script_component.hpp"

// The sections take 20 seconds and fade for 5 seconds at each end, see CfgSounds
#define INTERVAL 15
// seconds until the next try while there is no wind to hear
#define RETRY 1
// seconds over which the wind is averaged. A gust takes about 10
#define AVERAGE 15
// a gust: this much above the average, in m/s and as a share, and seconds between two of them
#define GUST_SPEED 1
#define GUST_SHARE 1.12
#define GUST_PAUSE 8

/*
* Author: Zorn
* The sound of the wind for this player. It follows the wind of the game all the time, with and without a storm, so one hears as much wind
* as one sees. The storms only add special sounds.
*
* Notes:
* - The volume of a sound can't be changed while it plays. So the steady wind changes every 15 seconds with a cross-fade, and a gust is a
*   sound of its own on top.
* - storm_fx_wind_sound holds the time of the next section, the average speed, the sounds that are left of each kind, and the end of the
*   pause between gusts.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [storm_fx_wind_fnc_soundTick, 0.5] call CBA_fnc_addPerFrameHandler
*
* Public: No
*/

if ( isNil QGVAR(sound) ) then {
    GVAR(sound) = createHashMapFromArray [
        ["next", 0], ["nextGust", 0], ["average", ["wind"] call EFUNC(core,getSignal)], ["last", CBA_missionTime], ["queues", createHashMap], ["playing", []]
    ];
};

private _speed = ["wind"] call EFUNC(core,getSignal);
private _seconds = (CBA_missionTime - (GVAR(sound) get "last")) max 0 min AVERAGE;
private _average = GVAR(sound) get "average";
_average = _average + (_speed - _average) * _seconds / AVERAGE;
GVAR(sound) set ["average", _average];
GVAR(sound) set ["last", CBA_missionTime];

private _section = CBA_missionTime >= (GVAR(sound) get "next");
private _gust = CBA_missionTime >= (GVAR(sound) get "nextGust") && { _speed > _average + GUST_SPEED } && { _speed > _average * GUST_SHARE };
if ( !_section && !_gust ) exitWith {};

private _factor = SET(volume) * (linearConversion [0, 1, [[] call EFUNC(core,getFollowObject)] call EFUNC(core_sound,getInside), 1, INSIDE, true]);

private _fnc_play = {
    params ["_name", "_count", "_volume"];
    if ( _volume < 0.01 ) exitWith {};

    // each sound once before the first one comes again
    private _queue = (GVAR(sound) get "queues") getOrDefault [_name, [], true];
    if ( _queue isEqualTo [] ) then { for "_i" from 1 to _count do { _queue pushBack (_name + str _i) } };

    private _playing = (GVAR(sound) get "playing") select { soundParams _x isNotEqualTo [] };
    _playing pushBack (playSoundUI [_queue deleteAt (floor random count _queue), _volume, 1, true]);
    GVAR(sound) set ["playing", _playing];
};

if ( _section ) then {
    // the average, because a gust would stay for the whole section
    ([_average] call FUNC(getVolumes)) params ["_wind", "_roar"];
    [QGVAR(AmbienceWind), 3, _wind * _factor] call _fnc_play;
    [QGVAR(AmbienceHurricane), 3, _roar * _factor] call _fnc_play;
    GVAR(sound) set ["next", CBA_missionTime + ([RETRY, INTERVAL] select (_wind * _factor >= 0.01))];
};

if ( _gust ) then {
    [QGVAR(WindGust), 8, (([_speed] call FUNC(getVolumes)) select 0) * _factor] call _fnc_play;
    GVAR(sound) set ["nextGust", CBA_missionTime + GUST_PAUSE];
};
