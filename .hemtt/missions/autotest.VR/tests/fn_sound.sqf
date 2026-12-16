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
    ["no variables left", _variables, []] call autotest_fnc_checkEqual;
};

[
    ["Presets", {
        // storms of this suite, the effect presets are the real ones
        storm_core_classCache = createHashMap;
        {
            _x params ["_name", "_presets"];
            storm_core_classCache set ["cfgstorm_presets/" + toLowerANSI _name, createHashMapFromArray [
                ["classname", _name], ["scope", 2], ["displayname", ""],
                ["sound", createHashMapFromArray [ ["presets", _presets apply { "storm_fx_sound_" + _x }], ["coef", 1] ]]
            ]];
        } forEach [
            ["sound_Both",    ["WindLong", "WindBursts"]],
            ["sound_Long",    ["WindLong"]],
            ["sound_Bursts",  ["WindBursts"]],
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
        ["all presets", _names, ["storm_fx_sound_WindBursts", "storm_fx_sound_WindLong"]] call autotest_fnc_checkEqual;

        {
            private _preset = ["CfgStorm_EffectPresets", _x] call storm_core_fnc_getPreset;
            [_x + ": stackable slot", ([_x] call storm_core_fnc_resolveEffectPreset) param [1, ""], "sound_" + _x] call autotest_fnc_checkEqual;

            private _missing = ["distancemin", "distancemax", "pausemin", "pausemax"] select { !((_preset getOrDefault [_x, ""]) isEqualType 0) };
            [_x + ": all values are numbers", _missing, []] call autotest_fnc_checkEqual;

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
                _object setPosASL [0, 0, _height];
                private _got = ([_bursts, _object, 1] call storm_fx_sound_fnc_getPosition) select 2;
                [_name, abs (_got - _expected) < 0.5, _got] call autotest_fnc_check;
            };
        } forEach [
            ["at the height of an aircraft", 800, 805],
            ["not below the ground", -50, 5 + ((getTerrainHeightASL [0, 0]) max 0)]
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
    }, 40]
]
