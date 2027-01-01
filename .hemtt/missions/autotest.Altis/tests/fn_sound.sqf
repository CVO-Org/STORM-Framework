/*
* Author: Zorn
* The effect "sound" through the whole chain: request, loop of core, timers, sounds in the game and cleanup.
* Whether it sounds good is nothing a test can tell.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["sound"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

#define SLOT(var1) ("sound_storm_fx_sound_" + var1)

// a value of a slot, for example "source" or "helper". nil if the slot doesn't exist
autotest_helper_fnc_soundValue = {
    params ["_slot", "_key"];
    ((missionNamespace getVariable ["storm_fx_sound_slots", createHashMap]) getOrDefault [_slot, createHashMap]) get _key
};

autotest_helper_fnc_soundSlots = {
    private _slots = keys (missionNamespace getVariable ["storm_fx_sound_slots", createHashMap]);
    _slots sort true;
    _slots
};

// is a sound of this slot playing?
autotest_helper_fnc_soundPlays = {
    params ["_slot"];
    !isNull ([_slot, "source"] call autotest_helper_fnc_soundValue)
};

// timers in the list of CBA. Newer versions have a list of their own for handlers that run every frame
autotest_helper_fnc_soundTimers = {
    private _handlers = cba_common_perFrameHandlerArray + (missionNamespace getVariable ["cba_common_eachFrameHandlerArray", []]);
    { (_x select 0) isEqualTo storm_fx_sound_fnc_tick } count _handlers
};

// all sounds of say3D in the game
autotest_helper_fnc_soundsInGame = { allMissionObjects "#soundonvehicle" };

autotest_helper_fnc_checkNoSounds = {
    ["no sound left in the game", [{ call autotest_helper_fnc_soundsInGame isEqualTo [] }, 2] call autotest_fnc_waitFor] call autotest_fnc_check;
    ["no timer left", call autotest_helper_fnc_soundTimers, 0] call autotest_fnc_checkEqual;
    private _variables = allVariables missionNamespace select {
        (_x select [0, 15]) == "storm_fx_sound_" && { !("_fnc_" in toLowerANSI _x) } && { !isNil { missionNamespace getVariable _x } }
    };
    _variables = _variables apply { toLowerANSI _x };
    _variables sort true;
    ["only the settings and the wind are left", _variables, ["storm_fx_sound_set_volume", "storm_fx_sound_set_windvolume", "storm_fx_sound_wind"]] call autotest_fnc_checkEqual;
};

// puts a storm with the given sound presets into the cache of the preset loader
autotest_helper_fnc_soundStorm = {
    params ["_name", "_presets"];
    if ( isNil "storm_core_classCache" ) then { storm_core_classCache = createHashMap };
    storm_core_classCache set ["cfgstorms/" + toLowerANSI _name, createHashMapFromArray [
        ["classname", _name], ["scope", 2], ["displayname", ""],
        ["sounds", _presets apply { "storm_fx_sound_" + _x }]
    ]];
};

[
    ["The wind sound follows the wind", {
        private _volumes = [0, 5, 10, 15, 20, 30] apply { [_x] call storm_fx_sound_fnc_getWindVolumes };
        ["no sound without wind", _volumes select 0, [0, 0]] call autotest_fnc_checkEqual;
        private _wrong = [];
        { if ( _forEachIndex > 0 && { _forEachIndex < 5 } && { (_x select 0) <= ((_volumes select (_forEachIndex - 1)) select 0) } ) then { _wrong pushBack _x } } forEach _volumes;
        ["louder with more wind", _wrong, []] call autotest_fnc_checkEqual;
        ["the roar only in a strong storm", [(_volumes select 3) select 1, ((_volumes select 5) select 1) > 1], [0, true]] call autotest_fnc_checkEqual;

        {
            private _name = _x;
            ["the sound exists: " + _name, fileExists ((getArray (configFile >> "CfgSounds" >> _name >> "sound") select 0) trim ["\", 1])] call autotest_fnc_check;
        } forEach ["storm_fx_sound_AmbienceWind1", "storm_fx_sound_AmbienceHurricane3", "storm_fx_sound_WindGust1", "storm_fx_sound_WindGust8"];

        private _fnc_playing = { (storm_fx_sound_wind get "playing") findIf { soundParams _x isNotEqualTo [] } > -1 };
        0 setGusts 0;
        setWind [0, 10, true];
        storm_fx_sound_wind set ["average", 10];
        storm_fx_sound_wind set ["next", 0];
        ["steady wind", [_fnc_playing, 3] call autotest_fnc_waitFor, storm_fx_sound_wind] call autotest_fnc_check;

        // the wind needs many seconds to get to what setWind has set, see WEATHER-ENGINE.md. So the average is compared with the wind that is there
        setWind [0, 14, true];
        ["condition: wind", [{ vectorMagnitude wind > 5 }, 40] call autotest_fnc_waitFor, wind] call autotest_fnc_check;
        isNil {
            storm_fx_sound_wind set ["average", vectorMagnitude wind / 2];
            storm_fx_sound_wind set ["nextGust", 0];
        };
        ["a gust on top", [{ (storm_fx_sound_wind get "nextGust") > 0 }, 3] call autotest_fnc_waitFor, [wind, storm_fx_sound_wind]] call autotest_fnc_check;

        // below 2 m/s there is nothing to hear
        setWind [0, 0, true];
        ["condition: no wind", [{ vectorMagnitude wind < 1.8 }, 60] call autotest_fnc_waitFor, wind] call autotest_fnc_check;
        storm_fx_sound_wind set ["average", vectorMagnitude wind];
        storm_fx_sound_wind set ["next", 0];
        private _playing = +(storm_fx_sound_wind get "playing");
        uiSleep 3;
        ["nothing new without wind", (storm_fx_sound_wind get "playing") - _playing, []] call autotest_fnc_checkEqual;
        { stopSound _x } forEach _playing;
        setWind [0, 0, false];
    }, 130],

    ["Presets", {
        // the presets follow the wind: with a strong one, only the storm sets the intensity. Until the suite puts it back
        [60] call autotest_helper_fnc_windSignal;

        // storms of this suite, the effect presets are the real ones
        storm_core_classCache = createHashMap;
        {
            _x params ["_name", "_presets"];
            storm_core_classCache set ["cfgstorms/" + toLowerANSI _name, createHashMapFromArray [
                ["classname", _name], ["scope", 2], ["displayname", ""],
                ["sounds", _presets apply { "storm_fx_sound_" + _x }]
            ]];
        } forEach [
            ["sound_Both",    ["WindLong", "WindBursts"]],
            ["sound_Long",    ["WindLong"]],
            ["sound_Bursts",  ["WindBursts"]],
            ["sound_Gusts",   ["Gusts"]],
            ["sound_Own1",    ["Own1"]],
            ["sound_Own2",    ["Own2"]],
            ["sound_Mission", ["Mission"]],
            ["sound_Bad",     ["Bad"]]
        ];

        // Own1 and Own2 share a slot. Like classes in a mission that don't inherit from the base class: no other values
        {
            _x params ["_name", "_slot", "_sounds"];
            storm_core_classCache set ["cfgstorm_effectpresets/storm_fx_sound_" + toLowerANSI _name, createHashMapFromArray [
                ["classname", "storm_fx_sound_" + _name], ["scope", 2], ["effect", "sound"], ["slot", _slot], ["sounds", _sounds]
            ]];
        } forEach [
            ["Own1",    "autotest_own", ["storm_fx_sound_WindLong1"]],
            ["Own2",    "autotest_own", ["storm_fx_sound_WindLong2"]],
            ["Mission", "",             ["autotest_sound", "autotest_doesNotExist"]],
            ["Bad",     "",             ["autotest_doesNotExist"]]
        ];

        private _names = "getText (_x >> 'effect') == 'sound' && { getNumber (_x >> 'scope') == 2 }" configClasses (configFile >> "CfgStorm_EffectPresets");
        _names = _names apply { configName _x };
        _names sort true;
        ["all presets", _names, [
            "storm_fx_sound_AmbienceHail", "storm_fx_sound_AmbienceHurricane", "storm_fx_sound_AmbienceWind", "storm_fx_sound_Corners",
            "storm_fx_sound_Gusts", "storm_fx_sound_WindBursts", "storm_fx_sound_WindLong"
        ]] call autotest_fnc_checkEqual;

        {
            private _preset = ["CfgStorm_EffectPresets", _x] call storm_core_fnc_getPreset;
            [_x + ": stackable slot", ([_x] call storm_core_fnc_resolveEffectPreset) param [1, ""], "sound_" + _x] call autotest_fnc_checkEqual;

            private _missing = ["distancemin", "distancemax", "pausemin", "pausemax", "volume", "intensitystart", "interval", "signalmin", "signalmax"] select { !((_preset getOrDefault [_x, ""]) isEqualType 0) };
            [_x + ": all values are numbers", _missing, []] call autotest_fnc_checkEqual;

            [_x + ": follows the wind", _preset get "signal", ["wind", ""] select (_x isEqualTo "storm_fx_sound_AmbienceHail")] call autotest_fnc_checkEqual;

            private _sounds = _preset get "sounds";
            [_x + ": has sounds", count _sounds > 1, _sounds] call autotest_fnc_check;
            {
                private _file = getArray (configFile >> "CfgSounds" >> _x >> "sound") param [0, ""];
                _file = _file trim ["\", 1];
                [_x + ": the file exists", _file isNotEqualTo "" && { fileExists _file }, _file] call autotest_fnc_check;
            } forEach _sounds;
        } forEach _names;
    }],

    ["Pause and distance follow the intensity", {
        private _long = ["CfgStorm_EffectPresets", "storm_fx_sound_WindLong"] call storm_core_fnc_getPreset;
        private _bursts = ["CfgStorm_EffectPresets", "storm_fx_sound_WindBursts"] call storm_core_fnc_getPreset;

        {
            _x params ["_intensity", "_pause", "_distanceLong", "_distanceBursts"];
            private _name = format ["intensity %1", _intensity];
            [_name + ": pause", [_long, _intensity] call storm_fx_sound_fnc_getPause, _pause] call autotest_fnc_checkEqual;

            private _got = player distance2D ([_long, player, _intensity] call storm_fx_sound_fnc_getPosition);
            [_name + ": distance of WindLong", abs (_got - _distanceLong) < 0.5, _got] call autotest_fnc_check;
            _got = player distance2D ([_bursts, player, _intensity] call storm_fx_sound_fnc_getPosition);
            [_name + ": distance of WindBursts", abs (_got - _distanceBursts) < 0.5, _got] call autotest_fnc_check;
        } forEach [
            [0,   30, 1000, 50  ],
            [0.5, 15, 625,  27.5],
            [1,   0,  250,  5   ],
            // a single sound can be up to 20 % above the intensity of the storm
            [1.2, 0,  250,  5   ]
        ];

        setWind [6, -4, true];
        uiSleep 0.5;
        isNil {
            private _offset = ([_long, player, 1] call storm_fx_sound_fnc_getPosition) vectorDiff getPosASL player;
            private _cos = (vectorNormalized [_offset select 0, _offset select 1, 0]) vectorCos (vectorNormalized [wind select 0, wind select 1, 0]);
            ["WindLong comes from upwind", _cos < -0.95, [_cos, wind, _offset]] call autotest_fnc_check;
        };

        private _fixed = +_bursts;
        _fixed set ["direction", 90];
        private _direction = player getDir ([_fixed, player, 0.5] call storm_fx_sound_fnc_getPosition);
        ["fixed direction", abs (_direction - 90) < 1, _direction] call autotest_fnc_check;

        private _object = "Helper_Base_F" createVehicleLocal [0, 0, 0];
        {
            _x params ["_name", "_height", "_expected"];
            isNil {
                _object setPosASL [autotest_base select 0, autotest_base select 1, _height];
                private _got = ([_bursts, _object, 1] call storm_fx_sound_fnc_getPosition) select 2;
                [_name, abs (_got - _expected) < 0.5, _got] call autotest_fnc_check;
            };
        } forEach [
            ["at the height of an aircraft", 800, 805],
            ["not below the ground", -50, 5 + ((getTerrainHeightASL autotest_base) max 0)]
        ];
        deleteVehicle _object;
    }],

    ["One timer per slot", {
        call autotest_helper_fnc_checkNoSounds;

        // also what a late joiner gets: the effect starts in the middle of a storm
        ["sound_Both", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        ["two presets, two slots", call autotest_helper_fnc_soundSlots, [SLOT("WindBursts"), SLOT("WindLong")]] call autotest_fnc_checkEqual;
        ["two timers", call autotest_helper_fnc_soundTimers, 2] call autotest_fnc_checkEqual;
        ["the long sound plays at once", [SLOT("WindLong")] call autotest_helper_fnc_soundPlays] call autotest_fnc_check;
        ["the burst plays at once", [SLOT("WindBursts")] call autotest_helper_fnc_soundPlays] call autotest_fnc_check;

        private _keys = ["source", "helper", "handle"];
        private _before = _keys apply { [SLOT("WindLong"), _x] call autotest_helper_fnc_soundValue };

        ["sound_Both", 6, 0.4] call storm_core_fnc_request;
        uiSleep 2;
        private _after = _keys apply { [SLOT("WindLong"), _x] call autotest_helper_fnc_soundValue };
        ["transition: same sound, helper and timer", _after, _before] call autotest_fnc_checkEqual;

        private _intensity = [SLOT("WindLong"), "intensity"] call autotest_helper_fnc_soundValue;
        ["transition: the intensity is on its way", _intensity > 0.45 && { _intensity < 0.95 }, _intensity] call autotest_fnc_check;

        ["sound_Both", 4, 0.8] call storm_core_fnc_request;
        uiSleep 2;
        _after = _keys apply { [SLOT("WindLong"), _x] call autotest_helper_fnc_soundValue };
        ["request in the middle of it: the same", _after, _before] call autotest_fnc_checkEqual;
        ["still two timers", call autotest_helper_fnc_soundTimers, 2] call autotest_fnc_checkEqual;

        [0] call storm_core_fnc_stop;
        uiSleep 1.5;
        ["the long sound is cut off", isNull (_before select 0)] call autotest_fnc_check;
        ["its helper is deleted", isNull (_before select 1)] call autotest_fnc_check;
        call autotest_helper_fnc_checkNoSounds;
    }],

    ["Another storm", {
        ["sound_Long", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        private _source = [SLOT("WindLong"), "source"] call autotest_helper_fnc_soundValue;
        ["the first storm plays", !isNil "_source" && { !isNull _source }] call autotest_fnc_check;

        ["sound_Bursts", 3, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        ["old and new during the transition", call autotest_helper_fnc_soundSlots, [SLOT("WindBursts"), SLOT("WindLong")]] call autotest_fnc_checkEqual;
        uiSleep 3;
        ["only the new one afterwards", call autotest_helper_fnc_soundSlots, [SLOT("WindBursts")]] call autotest_fnc_checkEqual;
        ["one timer", call autotest_helper_fnc_soundTimers, 1] call autotest_fnc_checkEqual;
        ["the old sound is gone", isNull _source] call autotest_fnc_check;

        [0] call storm_core_fnc_stop;
        uiSleep 1.5;
        call autotest_helper_fnc_checkNoSounds;
    }],

    ["Another preset in the same slot", {
        ["sound_Own1", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        private _first = ["autotest_own", "source"] call autotest_helper_fnc_soundValue;
        ["the first preset plays", !isNil "_first" && { !isNull _first }] call autotest_fnc_check;
        ["missing values come from the base class", (["autotest_own", "preset"] call autotest_helper_fnc_soundValue) get "pausemax", 30] call autotest_fnc_checkEqual;

        ["sound_Own2", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        ["the second one has replaced it", ["autotest_own", "sounds"] call autotest_helper_fnc_soundValue, ["storm_fx_sound_WindLong2"]] call autotest_fnc_checkEqual;
        ["the second one plays", ["autotest_own"] call autotest_helper_fnc_soundPlays] call autotest_fnc_check;
        ["the first sound is gone", isNull _first] call autotest_fnc_check;
        ["one timer", call autotest_helper_fnc_soundTimers, 1] call autotest_fnc_checkEqual;

        [0] call storm_core_fnc_stop;
        uiSleep 1.5;
        call autotest_helper_fnc_checkNoSounds;
    }],

    ["One sound after the other", {
        ["sound_Bursts", 0, 1] call storm_core_fnc_request;
        private _started = [{ [SLOT("WindBursts")] call autotest_helper_fnc_soundPlays }, 3] call autotest_fnc_waitFor;
        ["first sound", _started] call autotest_fnc_check;

        private _first = [SLOT("WindBursts"), "source"] call autotest_helper_fnc_soundValue;
        // the longest one takes 16 seconds
        ["the game deletes the source when it has ended", [{ isNull _this }, 20, _first] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _ended = CBA_missionTime;

        // up to 20 % below intensity 1, so the pause is 6 seconds at most
        ["second sound within 8 seconds", [{ [SLOT("WindBursts")] call autotest_helper_fnc_soundPlays }, 8] call autotest_fnc_waitFor] call autotest_fnc_check;
        [format ["pause of %1 s", CBA_missionTime - _ended]] call autotest_fnc_log;
        ["one sound at a time", count (call autotest_helper_fnc_soundsInGame), 1] call autotest_fnc_checkEqual;
        ["two of five are used up", count ([SLOT("WindBursts"), "queue"] call autotest_helper_fnc_soundValue), 3] call autotest_fnc_checkEqual;

        [0] call storm_core_fnc_stop;
        uiSleep 1.5;
        call autotest_helper_fnc_checkNoSounds;
    }, 60],

    ["A storm that builds up starts quietly", {
        // the pause is 30 seconds at the start and gets shorter with the intensity: the first sound is due after 12 seconds
        private _start = CBA_missionTime;
        ["sound_Long", 20, 1] call storm_core_fnc_request;
        uiSleep 2;
        ["the slot exists", call autotest_helper_fnc_soundSlots, [SLOT("WindLong")]] call autotest_fnc_checkEqual;
        ["no sound yet", [SLOT("WindLong")] call autotest_helper_fnc_soundPlays, false] call autotest_fnc_checkEqual;

        [{ [SLOT("WindLong")] call autotest_helper_fnc_soundPlays }, 18] call autotest_fnc_waitFor;
        private _time = CBA_missionTime - _start;
        ["first sound after about 12 seconds", abs (_time - 12) < 2, _time] call autotest_fnc_check;

        [0] call storm_core_fnc_stop;
        uiSleep 1.5;
        call autotest_helper_fnc_checkNoSounds;
    }, 40],

    ["Gusts only in stronger wind", {
        // silent up to 8 m/s, however strong the storm is
        [7] call autotest_helper_fnc_windSignal;
        ["sound_Gusts", 0, 1] call storm_core_fnc_request;
        uiSleep 2;
        ["the slot exists", call autotest_helper_fnc_soundSlots, [SLOT("Gusts")]] call autotest_fnc_checkEqual;
        private _new = [{ [SLOT("Gusts")] call autotest_helper_fnc_soundPlays }, 6] call autotest_fnc_waitFor;
        ["no gust in weak wind", _new, false] call autotest_fnc_checkEqual;

        // at intensity 1 the pause is 7.4 seconds at most, also for the first gust
        [60] call autotest_helper_fnc_windSignal;
        private _start = CBA_missionTime;
        ["a gust in strong wind", [{ [SLOT("Gusts")] call autotest_helper_fnc_soundPlays }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
        [format ["first gust after %1 s", CBA_missionTime - _start]] call autotest_fnc_log;

        // upwind, so the direction follows the wind
        private _helper = [SLOT("Gusts"), "helper"] call autotest_helper_fnc_soundValue;
        private _distance = player distance2D _helper;
        ["close by", _distance >= 4 && { _distance <= 41 }, _distance] call autotest_fnc_check;

        [0] call storm_core_fnc_stop;
        uiSleep 1.5;
        call autotest_helper_fnc_checkNoSounds;
    }, 40],

    ["Sound from the mission", {
        ["sound_Mission", 0, 1] call storm_core_fnc_request;
        uiSleep 2;
        ["a class that doesn't exist is left out", [SLOT("Mission"), "sounds"] call autotest_helper_fnc_soundValue, ["autotest_sound"]] call autotest_fnc_checkEqual;
        ["the sound of the mission plays", [SLOT("Mission")] call autotest_helper_fnc_soundPlays] call autotest_fnc_check;

        [0] call storm_core_fnc_stop;
        uiSleep 1.5;
        call autotest_helper_fnc_checkNoSounds;
    }],

    ["Preset without a usable sound", {
        ["sound_Bad", 0, 1] call storm_core_fnc_request;
        uiSleep 2.5;
        ["the storm runs", !isNil "storm_core_state"] call autotest_fnc_check;
        call autotest_helper_fnc_checkNoSounds;

        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;
    }],

    ["No sound after the storm", {
        ["sound_Both", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        private _helpers = ["WindLong", "WindBursts"] apply { [SLOT(_x), "helper"] call autotest_helper_fnc_soundValue };
        ["both slots have a helper", _helpers findIf { isNull _x }, -1] call autotest_fnc_checkEqual;

        [3] call storm_core_fnc_stop;
        uiSleep 1;
        ["still there while it fades out", count (call autotest_helper_fnc_soundSlots), 2] call autotest_fnc_checkEqual;

        [6] call autotest_helper_fnc_checkClean;
        call autotest_helper_fnc_checkNoSounds;
        ["no helper left", _helpers findIf { !isNull _x }, -1] call autotest_fnc_checkEqual;

        // at full intensity the next sound comes after 6 seconds at most, so a timer that goes on would show up
        private _new = [{ call autotest_helper_fnc_soundsInGame isNotEqualTo [] }, 10] call autotest_fnc_waitFor;
        ["no new sound within 10 seconds", _new, false] call autotest_fnc_checkEqual;

        storm_core_classCache = nil;
    }, 40],

    ["Volume of the 2D layers", {
        private _wind = ["CfgStorm_EffectPresets", "storm_fx_sound_AmbienceWind"] call storm_core_fnc_getPreset;
        private _hurricane = ["CfgStorm_EffectPresets", "storm_fx_sound_AmbienceHurricane"] call storm_core_fnc_getPreset;
        private _check = {
            params ["_name", "_arguments", "_expected"];
            private _got = _arguments call storm_fx_sound_fnc_getVolume;
            [_name, abs (_got - _expected) < 0.001, [_got, _expected]] call autotest_fnc_check;
        };

        ["setting is 100 % by default", storm_fx_sound_set_volume, 1] call autotest_fnc_checkEqual;
        ["wind at 0",            [_wind, 0, 0],         0   ] call _check;
        ["wind at a half",       [_wind, 0.5, 0],       0.9 ] call _check;
        ["wind at 1",            [_wind, 1, 0],         1.8 ] call _check;
        ["hurricane at a half",  [_hurricane, 0.5, 0],  0.7 ] call _check;
        ["inside a building",    [_wind, 1, 1],         0.72] call _check;

        ["storm_fx_sound_set_volume", 0.5, 0, "client"] call CBA_settings_fnc_set;
        ["setting 50 %",         [_wind, 1, 0],         0.9 ] call _check;
        ["storm_fx_sound_set_volume", 1, 0, "client"] call CBA_settings_fnc_set;
    }],

    ["2D layers overlap and stop with the storm", {
        ["sound_Ambience", ["AmbienceWind", "AmbienceHurricane"]] call autotest_helper_fnc_soundStorm;
        // the roar starts at 16 m/s
        [12] call autotest_helper_fnc_windSignal;
        ["sound_Ambience", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        private _first = [SLOT("AmbienceWind"), "playing"] call autotest_helper_fnc_soundValue;
        ["the wind plays at once", count _first, 1] call autotest_fnc_checkEqual;
        ["the game knows the sound", soundParams (_first select 0) isNotEqualTo []] call autotest_fnc_check;
        // volume 1 in the command and in CfgSounds
        [format ["parameters of the sound: %1", soundParams (_first select 0)]] call autotest_fnc_log;
        ["the hurricane is silent at 12 m/s", [SLOT("AmbienceHurricane"), "playing"] call autotest_helper_fnc_soundValue, []] call autotest_fnc_checkEqual;
        ["a timer for each layer", call autotest_helper_fnc_soundTimers, 2] call autotest_fnc_checkEqual;

        [60] call autotest_helper_fnc_windSignal;
        private _joined = [{ ([SLOT("AmbienceHurricane"), "playing"] call autotest_helper_fnc_soundValue) isNotEqualTo [] }, 4] call autotest_fnc_waitFor;
        ["it joins in when the wind gets stronger", _joined] call autotest_fnc_check;

        private _overlap = [{ count ([SLOT("AmbienceWind"), "playing"] call autotest_helper_fnc_soundValue) isEqualTo 2 }, 17] call autotest_fnc_waitFor;
        ["the next section starts before the first one ends", _overlap && { soundParams (_first select 0) isNotEqualTo [] }] call autotest_fnc_check;

        private _ids = ([SLOT("AmbienceWind"), "playing"] call autotest_helper_fnc_soundValue) + ([SLOT("AmbienceHurricane"), "playing"] call autotest_helper_fnc_soundValue);
        [0] call storm_core_fnc_stop;
        uiSleep 1.5;
        ["all sections have stopped", _ids select { soundParams _x isNotEqualTo [] }, []] call autotest_fnc_checkEqual;
        call autotest_helper_fnc_checkNoSounds;
        storm_core_classCache = nil;
    }, 60],

    ["Corners of buildings", {
        ["nothing in open terrain", [player, 75] call storm_fx_sound_fnc_getCorner, []] call autotest_fnc_checkEqual;

        // like during a transition: the first sound is due after the pause, 2 seconds at intensity 1
        ["autotest_corner", "storm_fx_sound_Corners", 1, 1, 60] call storm_fx_sound_fnc_apply;
        uiSleep 6;
        ["open terrain: waits for the longest pause", ["autotest_corner"] call autotest_helper_fnc_soundPlays, false] call autotest_fnc_checkEqual;

        private _house = createVehicle ["Land_i_House_Small_03_V1_F", player getPos [35, 60], [], 0, "CAN_COLLIDE"];
        _house setDir 30;
        setWind [6, -4, true];
        uiSleep 0.5;

        for "_i" from 1 to 4 do {
            isNil {
                private _corner = [player, 75] call storm_fx_sound_fnc_getCorner;
                if ( _corner isEqualTo [] ) exitWith { ["finds the house", false] call autotest_fnc_check };

                // across the wind, all corners of the house lie between the two that can be chosen
                private _across = vectorNormalized [-(wind select 1), wind select 0, 0];
                (0 boundingBoxReal _house) params ["_min", "_max"];
                private _all = [];
                { private _x1 = _x; { _all pushBack ((_house modelToWorldWorld [_x1, _x, 0]) vectorDotProduct _across) } forEach [_min select 1, _max select 1] } forEach [_min select 0, _max select 0];
                private _got = _corner vectorDotProduct _across;
                private _error = (abs (_got - selectMin _all)) min (abs (_got - selectMax _all));
                ["outermost corner across the wind", _error < 0.5, _error] call autotest_fnc_check;

                private _height = (_corner select 2) - ((_house modelToWorldWorld _min) select 2);
                ["at most 3 m above the bottom of the house", _height > 0 && { _height < 3.2 }, _height] call autotest_fnc_check;
            };
        };

        ["plays once there is a building", [{ ["autotest_corner"] call autotest_helper_fnc_soundPlays }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _distance = (["autotest_corner", "helper"] call autotest_helper_fnc_soundValue) distance2D _house;
        ["the sound is at the house", _distance < (0 boundingBoxReal _house) select 2, _distance] call autotest_fnc_check;

        ["autotest_corner"] call storm_fx_sound_fnc_remove;
        deleteVehicle _house;
        uiSleep 0.5;
        call autotest_helper_fnc_checkNoSounds;
    }, 40],

    ["Corners in a running storm without buildings", {
        // what a late joiner gets in the desert: a gust at once, somewhere around
        ["autotest_corner", "storm_fx_sound_Corners", 1, 1, 0] call storm_fx_sound_fnc_apply;
        uiSleep 1;
        ["a gust around the player", ["autotest_corner"] call autotest_helper_fnc_soundPlays] call autotest_fnc_check;
        private _distance = (["autotest_corner", "helper"] call autotest_helper_fnc_soundValue) distance2D player;
        ["as close as the intensity says", abs (_distance - 10) < 1, _distance] call autotest_fnc_check;

        ["autotest_corner"] call storm_fx_sound_fnc_remove;
        call autotest_helper_fnc_checkNoSounds;
    }],

    ["Shelter from the wind", {
        // the tests before had a fixed wind
        [] call autotest_helper_fnc_windSignal;

        ["on foot in the open", [player] call storm_fx_sound_fnc_getInside, 0] call autotest_fnc_checkEqual;

        {
            _x params ["_name", "_class", "_expected"];
            private _vehicle = createVehicle [_class, player getPos [20, 0], [], 0, "NONE"];
            player moveInDriver _vehicle;
            private _in = [{ objectParent player isEqualTo _this }, 5, _vehicle] call autotest_fnc_waitFor;
            uiSleep 1;
            ["player sits in the " + _name, _in] call autotest_fnc_check;
            [_name, [_vehicle] call storm_fx_sound_fnc_getInside, _expected] call autotest_fnc_checkEqual;

            moveOut player;
            [{ isNull objectParent player }, 5] call autotest_fnc_waitFor;
            ["next to the " + _name, [_vehicle] call storm_fx_sound_fnc_getInside, 0] call autotest_fnc_checkEqual;
            deleteVehicle _vehicle;
        } forEach [
            ["closed car", "B_MRAP_01_F",    1],
            ["quad bike",  "B_Quadbike_01_F", 0]
        ];

        player setPosATL autotest_base;
        player setVelocity [0, 0, 0];
    }, 40]
]
