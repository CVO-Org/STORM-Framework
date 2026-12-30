/*
* Author: Zorn
* The effect "particle" through the whole chain: request, loop of core, sources, client setting and cleanup.
* What it looks like is shown by tools\pictures.ps1 particles.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["particle"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

#define SLOT(var1) ("particle_storm_fx_particle_" + var1)

// first source of every slot that STORM holds: slot ID -> source
autotest_helper_fnc_sources = {
    private _sources = createHashMap;
    { _sources set [_x, _y select 2 select 0 select 0] } forEach (missionNamespace getVariable ["storm_fx_particle_sources", createHashMap]);
    _sources
};

// handlers that move the sources. Newer versions of CBA have a list of their own for handlers that run every frame
autotest_helper_fnc_moveHandlers = {
    private _handlers = cba_common_perFrameHandlerArray + (missionNamespace getVariable ["cba_common_eachFrameHandlerArray", []]);
    { (_x select 0) isEqualTo storm_fx_particle_fnc_moveSources } count _handlers
};

autotest_helper_fnc_checkNoSources = {
    ["no source left in the game", [{ allMissionObjects "#particlesource" isEqualTo [] }, 2] call autotest_fnc_waitFor] call autotest_fnc_check;
    private _variables = allVariables missionNamespace select {
        (_x select [0, 18]) == "storm_fx_particle_" && { !("_fnc_" in toLowerANSI _x) } && { !isNil { missionNamespace getVariable _x } }
    };
    _variables = _variables apply { toLowerANSI _x };
    _variables sort true;
    ["only the settings are left", _variables, ["storm_fx_particle_set_adaptive", "storm_fx_particle_set_amount"]] call autotest_fnc_checkEqual;
    ["no handler left", call autotest_helper_fnc_moveHandlers, 0] call autotest_fnc_checkEqual;
};

// distance between a source and where it belongs, calculated here on purpose and not with the function of the mod
autotest_helper_fnc_sourceError = {
    params ["_source", "_object", "_lead", "_windTime", "_height"];
    private _expected = getPosASL _object;
    _expected = _expected vectorAdd (velocity _object vectorMultiply _lead);
    _expected = _expected vectorDiff (wind vectorMultiply _windTime);
    _expected = _expected vectorAdd [0, 0, _height];
    getPosASL _source distance _expected
};

[
    ["Presets", {
        params ["_ctx"];

        // the frame rate of the test run must not change the numbers
        ["adapts to the frame rate by default", storm_fx_particle_set_adaptive] call autotest_fnc_check;
        ["storm_fx_particle_set_adaptive", false, 0, "client"] call CBA_settings_fnc_set;

        // storms of this suite, the effect presets are the real ones
        storm_core_classCache = createHashMap;
        {
            _x params ["_name", "_presets"];
            storm_core_classCache set ["cfgstorm_presets/" + toLowerANSI _name, createHashMapFromArray [
                ["classname", _name], ["scope", 2], ["displayname", ""],
                ["particle", createHashMapFromArray [ ["presets", _presets apply { "storm_fx_particle_" + _x }], ["coef", 1] ]]
            ]];
        } forEach [
            ["particle_Sand", ["Branches", "Dust_35", "Dust_100"]],
            ["particle_Snow", ["Snow", "Dust_35"]],
            ["particle_Dust", ["Dust_35"]],
            ["particle_Own1", ["Own1"]],
            ["particle_Own2", ["Own2"]],
            ["particle_Bad",  ["Bad"]]
        ];

        // two presets that share a slot, and one with a class that doesn't exist
        {
            _x params ["_name", "_slot", "_cloudlet"];
            private _preset = +(["CfgStorm_EffectPresets", "storm_fx_particle_Dust_35"] call storm_core_fnc_getPreset);
            _preset set ["classname", "storm_fx_particle_" + _name];
            _preset set ["slot", _slot];
            _preset set ["cloudlet", _cloudlet];
            storm_core_classCache set ["cfgstorm_effectpresets/storm_fx_particle_" + toLowerANSI _name, _preset];
        } forEach [
            ["Own1", "autotest_own", "storm_fx_particle_Dust_35"],
            ["Own2", "autotest_own", "storm_fx_particle_Dust_50"],
            ["Bad",  "",             "autotest_doesNotExist"    ]
        ];

        private _names = "getText (_x >> 'effect') == 'particle' && { getNumber (_x >> 'scope') == 2 }" configClasses (configFile >> "CfgStorm_EffectPresets");
        _names = _names apply { configName _x };
        _names sort true;
        ["all presets", _names, [
            "storm_fx_particle_Ash", "storm_fx_particle_Ash_Glowing", "storm_fx_particle_Ash_Light",
            "storm_fx_particle_Branches", "storm_fx_particle_Branches_Light",
            "storm_fx_particle_Dust_100", "storm_fx_particle_Dust_35", "storm_fx_particle_Dust_50",
            "storm_fx_particle_Dust_Cloud_Own", "storm_fx_particle_Dust_Cloud_Own_2", "storm_fx_particle_Dust_Cloud_Own_3", "storm_fx_particle_Dust_Cloud_Own_4", "storm_fx_particle_Dust_Cloud_Own_High",
            "storm_fx_particle_Dust_High",
            "storm_fx_particle_Embers", "storm_fx_particle_FrostMist",
            "storm_fx_particle_Hail", "storm_fx_particle_Hail_Large", "storm_fx_particle_HeatShimmer", "storm_fx_particle_IceCrystals",
            "storm_fx_particle_Leaves", "storm_fx_particle_Leaves_Dry", "storm_fx_particle_RainSplash",
            "storm_fx_particle_SandBands", "storm_fx_particle_SandGrains", "storm_fx_particle_SandHaze", "storm_fx_particle_SandLow", "storm_fx_particle_SandPuffs", "storm_fx_particle_SandPuffs_Dark", "storm_fx_particle_SandPuffs_High",
            "storm_fx_particle_Smoke_100", "storm_fx_particle_Smoke_50", "storm_fx_particle_Smoke_High",
            "storm_fx_particle_Snow", "storm_fx_particle_Snow_25", "storm_fx_particle_SnowBands",
            "storm_fx_particle_SnowBurst_35", "storm_fx_particle_SnowBurst_50", "storm_fx_particle_SnowBurst_75",
            "storm_fx_particle_SnowHaze", "storm_fx_particle_SnowHaze_High", "storm_fx_particle_SnowPuffs",
            "storm_fx_particle_Sparks", "storm_fx_particle_Sparks_Soft",
            "storm_fx_particle_Twigs"
        ]] call autotest_fnc_checkEqual;

        {
            private _preset = ["CfgStorm_EffectPresets", _x] call storm_core_fnc_getPreset;
            private _cloudlet = configFile >> "CfgCloudlets" >> _preset get "cloudlet";
            [_x + ": the cloudlet exists", isClass _cloudlet] call autotest_fnc_check;
            // or an aircraft flies above its own storm. What starts on the ground must not follow an aircraft at all
            private _onSurface = getText (_cloudlet >> "onSurface") == "true";
            [_x + ": starts at the height of the source, or stays near the ground", !_onSurface || { _preset get "altitudemax" > 0 }] call autotest_fnc_check;
            [_x + ": stackable slot", ([_x] call storm_core_fnc_resolveEffectPreset) param [1, ""], "particle_" + _x] call autotest_fnc_checkEqual;

            private _needed = getNumber (_cloudlet >> "lifeTime") / (_preset get "interval");
            [_x + ": leaves room for other particles", _needed < 12001, _needed] call autotest_fnc_check;

            private _night = _preset get "cloudletnight";
            if ( _night != "" ) then {
                private _nightClass = configFile >> "CfgCloudlets" >> _night;
                [_x + ": the cloudlet for the night exists", isClass _nightClass] call autotest_fnc_check;
                // setParticleClass doesn't change these on a running source: another value shows the wrong picture
                [_x + ": the same picture at night", [getText (_nightClass >> "particleShape"), getNumber (_nightClass >> "particleFSNtieth")], [getText (_cloudlet >> "particleShape"), getNumber (_cloudlet >> "particleFSNtieth")]] call autotest_fnc_checkEqual;
                private _nightInterval = [_preset get "interval", _preset get "intervalnight"] select (_preset get "intervalnight" > 0);
                [_x + ": leaves room at night", getNumber (_nightClass >> "lifeTime") / _nightInterval < 12001] call autotest_fnc_check;
            };

            private _inside = _preset get "cloudletinside";
            if ( _inside != "" ) then {
                private _insideClass = configFile >> "CfgCloudlets" >> _inside;
                [_x + ": the cloudlet for the inside exists", isClass _insideClass] call autotest_fnc_check;
                // the free way is only checked for the source itself: its particles have to start close to it
                private _spread = selectMax getArray (_insideClass >> "positionVar");
                [_x + ": starts close to its source", _spread <= 3 && { _onSurface || { getNumber (_insideClass >> "circleRadius") isEqualTo 0 } }, _spread] call autotest_fnc_check;
                [_x + ": leaves room inside", getNumber (_insideClass >> "lifeTime") / (_preset get "interval") < 12001] call autotest_fnc_check;
            };

            private _missing = ["intensitystart", "altitudemax", "needsrain", "interval", "leadtime", "leadtimeair", "windtime", "height", "intervalnight", "sources", "holdtime", "pausetime", "followwind", "placeradius", "placeheight"] select { !((_preset getOrDefault [_x, ""]) isEqualType 0) };
            [_x + ": all values are numbers", _missing, []] call autotest_fnc_checkEqual;
        } forEach _names;
    }],

    ["Interval follows intensity and setting", {
        private _fnc = storm_fx_particle_fnc_getInterval;
        private _check = {
            params ["_name", "_got", "_expected"];
            [_name, abs (_got - _expected) < 0.00001, [_got, _expected]] call autotest_fnc_check;
        };

        ["setting is 100 % by default", storm_fx_particle_set_amount, 1] call autotest_fnc_checkEqual;
        ["full",            [0.01, 1]    call _fnc, 0.01] call _check;
        ["half",            [0.01, 0.5]  call _fnc, 0.02] call _check;
        ["a tenth",         [0.01, 0.1]  call _fnc, 0.1 ] call _check;
        ["nearly nothing",  [0.01, 1e-5] call _fnc, 1   ] call _check;
        ["nothing",         [0.01, 0]    call _fnc, 0   ] call _check;
        ["not too short",   [0, 1]       call _fnc, 0.001] call _check;

        ["storm_fx_particle_set_amount", 0.5, 0, "client"] call CBA_settings_fnc_set;
        ["setting 50 %",    [0.01, 1]    call _fnc, 0.02] call _check;
        ["setting 50 % at half intensity", [0.01, 0.5] call _fnc, 0.04] call _check;
        ["setting can't go to 0", ["storm_fx_particle_set_amount", 0, 0, "client"] call CBA_settings_fnc_set, false] call autotest_fnc_checkEqual;
        ["storm_fx_particle_set_amount", 1, 0, "client"] call CBA_settings_fnc_set;
    }],

    ["Share of a preset: start, rain and altitude", {
        private _base = ["CfgStorm_EffectPresets", "storm_fx_particle_base"] call storm_core_fnc_loadClass;
        private _check = {
            params ["_name", "_values", "_intensity", "_expected", ["_object", objNull]];
            private _preset = +_base;
            _preset merge [createHashMapFromArray _values, true];
            private _got = [_preset, _intensity, _object] call storm_fx_particle_fnc_getAmount;
            [_name, abs (_got - _expected) < 0.001, [_got, _expected]] call autotest_fnc_check;
        };
        { _x call _check } forEach [
            ["the intensity",                 [],                          0.3,  0.3],
            ["below its start: nothing",      [["intensitystart", 0.5]],   0.4,  0  ],
            ["at its start: nothing",         [["intensitystart", 0.5]],   0.5,  0  ],
            ["halfway from its start",        [["intensitystart", 0.5]],   0.75, 0.5],
            ["full intensity: all of it",     [["intensitystart", 0.5]],   1,    1  ]
        ];

        isNil {
            { _x call _check } forEach [
                ["on the ground",             [["altitudemax", 15]], 1, 1, player]
            ];
            player setPosATL (autotest_base vectorAdd [0, 0, 40]);
            { _x call _check } forEach [
                ["40 m up: none on the ground", [["altitudemax", 15]], 1, 0, player],
                ["40 m up: up to 60 m",         [["altitudemax", 60]], 1, 1, player],
                ["40 m up: without a limit",    [],                    1, 1, player]
            ];
            player setPosATL autotest_base;
            player setVelocity [0, 0, 0];
        };

        private _rainBefore = rain;
        private _paramsBefore = rainParams;
        0 setRain 0;
        ["condition: it is dry", [{ rain < 0.01 }, 10] call autotest_fnc_waitFor, rain] call autotest_fnc_check;
        // the engine starts rain on its own with these clouds, so it is rarely exactly 0
        ["no rain, no splashes", [["needsrain", 1]], 1, rain] call _check;
        0 setRain 0.6;
        ["condition: it rains", [{ abs (rain - 0.6) < 0.1 }, 10] call autotest_fnc_waitFor, [rain, overcast]] call autotest_fnc_check;
        ["as much as the rain", [["needsrain", 1]], 1, rain] call _check;
        ["not more than the intensity", [["needsrain", 1]], 0.3, 0.3] call _check;
        private _snow = +_paramsBefore;
        _snow set [15, true];
        setRain _snow;
        ["condition: it snows", [{ rainParams select 15 }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["snow doesn't splash", [["needsrain", 1]], 1, 0] call _check;
        setRain _paramsBefore;
        0 setRain _rainBefore;
    }, 40],

    ["Fewer particles, and closer, in dense fog", {
        private _fnc_reach = {
            params ["_name", "_visibility"];
            private _preset = ["CfgStorm_EffectPresets", _name] call storm_core_fnc_getPreset;
            ([_preset, _preset get "cloudlet", _visibility] call storm_fx_particle_fnc_getReach) apply { round (_x * 100) / 100 }
        };
        {
            _x params ["_name", "_visibility", "_expected"];
            [format ["%1, sight %2 m", _name, _visibility], [_name, _visibility] call _fnc_reach, _expected] call autotest_fnc_checkEqual;
        } forEach [
            ["storm_fx_particle_Dust_100",  20000, [100, 1]],
            ["storm_fx_particle_Dust_100",  30,    [30, 0.3]],
            ["storm_fx_particle_Dust_100",  2,     [15, 0.15]],
            ["storm_fx_particle_Dust_35",   70,    [35, 1]],
            // places
            ["storm_fx_particle_SandBands", 15,    [15, 0.75]],
            // doesn't spread them
            ["storm_fx_particle_Branches",  5,     [0, 1]]
        ];
    }],

    ["In a building", {
        private _slot = "autotest_inside";
        private _name = "storm_fx_particle_Snow";
        private _house = createVehicle ["Land_i_House_Small_01_V1_F", autotest_base vectorAdd [0, 40, 0], [], 0, "CAN_COLLIDE"];
        private _fnc_sources = { (storm_fx_particle_sources get _slot) select 2 };
        setWind [4, 0, true];
        uiSleep 1;

        ["in the open", [player] call storm_fx_particle_fnc_isInside, false] call autotest_fnc_checkEqual;
        isNil { [_slot, _name, 1] call storm_fx_particle_fnc_apply };
        ["in the open: one source", count call _fnc_sources, 1] call autotest_fnc_checkEqual;

        player setPosATL (_house buildingPos 0);
        ["in the house", [{ [player] call storm_fx_particle_fnc_isInside }, 5] call autotest_fnc_waitFor, insideBuilding player] call autotest_fnc_check;
        private _old = (call _fnc_sources) select 0 select 0;
        isNil { [_slot, _name, 1] call storm_fx_particle_fnc_update };
        private _sources = +(call _fnc_sources);
        ["in the house: eight sources", { !isNull (_x select 0) } count _sources, 8] call autotest_fnc_checkEqual;
        // deleteVehicle takes effect with the next frame
        ["the one from outside is gone", [{ isNull _old }, 2] call autotest_fnc_waitFor] call autotest_fnc_check;

        // the same class, wind and height as the effect uses
        private _way = wind vectorMultiply getNumber (configFile >> "CfgCloudlets" >> "storm_fx_particle_Snow_Inside" >> "lifeTime");
        private _places = [];
        for "_i" from 1 to 6 do {
            isNil { _places append ((call _fnc_sources) apply { getPosASL (_x select 0) }) };
            uiSleep 0.7;
        };
        private _found = _places select { (_x select 2) > -500 };
        ["nearly every source finds a place", count _found > 0.8 * count _places, [count _found, count _places]] call autotest_fnc_check;
        ["the places change", count (_found arrayIntersect _found) > 16, count (_found arrayIntersect _found)] call autotest_fnc_check;
        private _roofed = _found select { !([_x, _x vectorAdd [0, 0, 40]] call storm_fx_particle_fnc_isFree) };
        ["open sky above all of them", _roofed, []] call autotest_fnc_checkEqual;
        private _blocked = _found select {
            private _end = _x vectorAdd _way;
            _end set [2, (getTerrainHeightASL _end) + 0.3];
            !([_x, _end] call storm_fx_particle_fnc_isFree)
        };
        // the wind may have turned a bit since the place was chosen
        ["the way of the particles is free", count _blocked <= 0.1 * count _found, [count _blocked, count _found]] call autotest_fnc_check;
        ["they are around the house", _found select { _x distance2D player > 45 }, []] call autotest_fnc_checkEqual;

        private _roof = getPosASL player;
        ["condition: a line through the roof isn't free", [_roof vectorAdd [0, 0, 1], _roof vectorAdd [0, 0, 20]] call storm_fx_particle_fnc_isFree, false] call autotest_fnc_checkEqual;

        player setPosATL autotest_base;
        ["outside again", [{ !([player] call storm_fx_particle_fnc_isInside) }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        isNil { [_slot, _name, 1] call storm_fx_particle_fnc_update };
        ["one source again", count call _fnc_sources, 1] call autotest_fnc_checkEqual;
        ["the eight are gone", [{ _sources findIf { !isNull (_x select 0) } < 0 }, 2] call autotest_fnc_waitFor] call autotest_fnc_check;

        // it goes on snowing below a tree
        private _tree = nearestTerrainObjects [autotest_base, ["TREE"], 1500] param [0, objNull];
        private _below = getPosASL _tree;
        _below set [2, (getTerrainHeightASL _below) + 1];
        _below = _below vectorAdd [0.6, 0, 0];
        private _hits = lineIntersectsSurfaces [_below, _below vectorAdd [0, 0, 20], objNull, objNull, true, 5, "GEOM", "FIRE"];
        [format ["above the place at %1: %2", _tree, _hits apply { _x select 2 }]] call autotest_fnc_log;
        ["a tree is no roof", [_below, _below vectorAdd [0, 0, 20]] call storm_fx_particle_fnc_isFree] call autotest_fnc_check;

        [_slot] call storm_fx_particle_fnc_remove;
        deleteVehicle _house;
        call autotest_helper_fnc_checkNoSources;
    }, 60],

    ["Amount adapts to the frame rate", {
        private _adapt = {
            params ["_fps", "_times"];
            for "_i" from 1 to _times do { [_fps] call storm_fx_particle_fnc_adaptAmount };
            round (storm_fx_particle_fpsFactor * 100)
        };

        isNil {
            ["turned off: no change", [10, 5] call _adapt, 100] call autotest_fnc_checkEqual;
            ["storm_fx_particle_set_adaptive", true, 0, "client"] call CBA_settings_fnc_set;
            ["small steps down", [20, 1] call _adapt, 95] call autotest_fnc_checkEqual;
            ["never below a half", [20, 30] call _adapt, 50] call autotest_fnc_checkEqual;
            ["interval at a half", abs (([0.01, 1] call storm_fx_particle_fnc_getInterval) - 0.02) < 0.00001] call autotest_fnc_check;
            ["no change in between", [35, 5] call _adapt, 50] call autotest_fnc_checkEqual;
            ["small steps up", [60, 1] call _adapt, 55] call autotest_fnc_checkEqual;
            ["back to full", [60, 30] call _adapt, 100] call autotest_fnc_checkEqual;
            ["storm_fx_particle_set_adaptive", false, 0, "client"] call CBA_settings_fnc_set;
            storm_fx_particle_fpsFactor = nil;
        };
    }],

    ["One source per slot", {
        call autotest_helper_fnc_checkNoSources;

        ["particle_Sand", 4, 1] call storm_core_fnc_request;
        uiSleep 1.5;

        private _sources = call autotest_helper_fnc_sources;
        private _slots = keys _sources;
        _slots sort true;
        ["three presets, three slots", _slots, [SLOT("Branches"), SLOT("Dust_100"), SLOT("Dust_35")]] call autotest_fnc_checkEqual;
        private _objects = values _sources;
        ["three different sources", count (_objects arrayIntersect _objects), 3] call autotest_fnc_checkEqual;
        ["all of them exist", _objects findIf { isNull _x }, -1] call autotest_fnc_checkEqual;
        ["no other source in the game", count allMissionObjects "#particlesource", 3] call autotest_fnc_checkEqual;

        ["one handler for all", call autotest_helper_fnc_moveHandlers, 1] call autotest_fnc_checkEqual;

        private _before = +_sources;
        ["particle_Sand", 2, 0.5] call storm_core_fnc_request;
        uiSleep 1.5;
        ["a new request keeps the sources", call autotest_helper_fnc_sources, _before] call autotest_fnc_checkEqual;
    }],

    ["Another storm", {
        private _before = call autotest_helper_fnc_sources;
        ["particle_Snow", 3, 1] call storm_core_fnc_request;
        uiSleep 1.5;

        private _slots = keys (call autotest_helper_fnc_sources);
        _slots sort true;
        ["old and new during the transition", _slots, [SLOT("Branches"), SLOT("Dust_100"), SLOT("Dust_35"), SLOT("Snow")]] call autotest_fnc_checkEqual;

        uiSleep 3;
        private _after = call autotest_helper_fnc_sources;
        _slots = keys _after;
        _slots sort true;
        ["only the new ones afterwards", _slots, [SLOT("Dust_35"), SLOT("Snow")]] call autotest_fnc_checkEqual;
        ["the preset in both storms keeps its source", _after get SLOT("Dust_35"), _before get SLOT("Dust_35")] call autotest_fnc_checkEqual;
        ["the old sources are deleted", isNull (_before get SLOT("Branches")) && { isNull (_before get SLOT("Dust_100")) }] call autotest_fnc_check;

        [0] call storm_core_fnc_stop;
        uiSleep 1.5;
        call autotest_helper_fnc_checkNoSources;
    }],

    ["Another preset in the same slot", {
        ["particle_Own1", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        private _first = (call autotest_helper_fnc_sources) getOrDefault ["autotest_own", objNull];
        ["first source", !isNull _first] call autotest_fnc_check;

        ["particle_Own2", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        private _second = (call autotest_helper_fnc_sources) getOrDefault ["autotest_own", objNull];
        ["replaced by the second", !isNull _second && { _second isNotEqualTo _first }] call autotest_fnc_check;
        ["first source is deleted", isNull _first] call autotest_fnc_check;

        [0] call storm_core_fnc_stop;
        uiSleep 1.5;
        call autotest_helper_fnc_checkNoSources;
    }],

    ["Unknown cloudlet", {
        ["particle_Bad", 0, 1] call storm_core_fnc_request;
        uiSleep 2.5;
        ["the storm runs", !isNil "storm_core_state"] call autotest_fnc_check;
        call autotest_helper_fnc_checkNoSources;

        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;
    }],

    ["Number of particles in the game", {
        // also what a late joiner gets: the effect starts in the middle of a storm
        ["particle_Dust", 0, 0.5] call storm_core_fnc_request;
        uiSleep 1.5;
        private _source = (call autotest_helper_fnc_sources) get SLOT("Dust_35");

        private _rate = [_source] call autotest_helper_fnc_countParticles;
        ["intensity 0.5: about 44 per second", abs (_rate - 44) < 9, _rate] call autotest_fnc_check;

        ["particle_Dust", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        _rate = [_source] call autotest_helper_fnc_countParticles;
        ["intensity 1: about 88 per second", abs (_rate - 88) < 18, _rate] call autotest_fnc_check;

        ["storm_fx_particle_set_amount", 0.2, 0, "client"] call CBA_settings_fnc_set;
        _rate = [_source] call autotest_helper_fnc_countParticles;
        ["setting 20 % during the storm: about 18 per second", abs (_rate - 18) < 5, _rate] call autotest_fnc_check;
        ["storm_fx_particle_set_amount", 1, 0, "client"] call CBA_settings_fnc_set;

        [0] call storm_core_fnc_stop;
        uiSleep 1.5;
        call autotest_helper_fnc_checkNoSources;
    }],

    ["No burst at intensity 0", {
        // what the loop calls at the start of a storm, but the source is ours alone, so nothing changes its interval
        private _arguments = ["autotest_zero", "storm_fx_particle_Snow", 0, 1, 600];
        isNil { _arguments call storm_fx_particle_fnc_apply };
        private _source = (call autotest_helper_fnc_sources) get "autotest_zero";
        private _rate = [_source] call autotest_helper_fnc_countParticles;
        ["not a single particle", _rate, 0] call autotest_fnc_checkEqual;

        ["autotest_zero", "storm_fx_particle_Snow"] call storm_fx_particle_fnc_remove;
        call autotest_helper_fnc_checkNoSources;
    }],

    ["Sources fly ahead", {
        setWind [6, -4, true];
        uiSleep 0.5;
        ["particle_Snow", 0, 0.2] call storm_core_fnc_request;
        uiSleep 1.5;
        private _sources = call autotest_helper_fnc_sources;
        private _snow = _sources get SLOT("Snow");
        private _dust = _sources get SLOT("Dust_35");

        [format ["wind %1", wind]] call autotest_fnc_log;
        isNil { autotest_error = [_snow, player, 2, 1.5, 11] call autotest_helper_fnc_sourceError };
        ["on foot: snow", autotest_error < 1, autotest_error] call autotest_fnc_check;
        isNil { autotest_error = [_dust, player, 4, 4, 2] call autotest_helper_fnc_sourceError };
        ["on foot: dust", autotest_error < 1, autotest_error] call autotest_fnc_check;

        {
            _x params ["_name", "_class", "_height", "_speed", "_lead"];
            private _vehicle = createVehicle [_class, autotest_base vectorAdd [0, 0, 500], [], 0, "FLY"];
            _vehicle allowDamage false;
            player moveInDriver _vehicle;
            private _handle = [{
                (_this select 0) params ["_vehicle", "_speed", "_height"];
                private _position = getPosASL _vehicle;
                _position set [2, (getTerrainHeightASL _position) + _height];
                _vehicle setPosASL _position;
                _vehicle setVelocity [0, _speed, 0];
            }, 0, [_vehicle, _speed, _height]] call CBA_fnc_addPerFrameHandler;
            uiSleep 2;

            isNil { autotest_error = [_dust, _vehicle, _lead, 4, 2] call autotest_helper_fnc_sourceError };
            // one frame of movement is fine
            [format ["%1: distance from the place it belongs", _name], autotest_error < _speed / 5, autotest_error] call autotest_fnc_check;
            [format ["%1: velocity %2, source %3 m ahead", _name, velocity _vehicle, (getPosASL _dust select 1) - (getPosASL _vehicle select 1)]] call autotest_fnc_log;

            [_handle] call CBA_fnc_removePerFrameHandler;
            moveOut player;
            deleteVehicle _vehicle;
            player setPosATL autotest_base;
            player setVelocity [0, 0, 0];
        } forEach [
            ["car",        "B_MRAP_01_F",          1,   25, 4],
            ["helicopter", "B_Heli_Light_01_F",    100, 60, 6]
        ];

        [0] call storm_core_fnc_stop;
        uiSleep 1.5;
        call autotest_helper_fnc_checkNoSources;

        autotest_error = nil;
        storm_core_classCache = nil;
        ["storm_fx_particle_set_adaptive", true, 0, "client"] call CBA_settings_fnc_set;
    }],

    ["Preset with only the necessary values", {
        // like a class in a mission that doesn't inherit from the base class
        storm_core_classCache = createHashMap;
        private _bare = createHashMapFromArray [
            ["classname", "autotest_bare"], ["scope", 2], ["effect", "particle"], ["cloudlet", "storm_fx_particle_Dust_35"]
        ];
        storm_core_classCache set ["cfgstorm_effectpresets/autotest_bare", _bare];
        storm_core_classCache set ["cfgstorm_presets/autotest_barestorm", createHashMapFromArray [
            ["classname", "autotest_bareStorm"], ["scope", 2], ["displayname", ""],
            ["particle", createHashMapFromArray [ ["presets", ["autotest_bare"]], ["coef", 1] ]]
        ]];

        ["autotest_bareStorm", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        private _source = (call autotest_helper_fnc_sources) getOrDefault ["particle_autotest_bare", objNull];
        ["the source exists", !isNull _source] call autotest_fnc_check;

        isNil { autotest_error = [_source, player, 5, 2, 2] call autotest_helper_fnc_sourceError };
        ["placed with the values of the base class", autotest_error < 1, autotest_error] call autotest_fnc_check;

        private _rate = [_source] call autotest_helper_fnc_countParticles;
        ["interval of the base class: about 100 per second", _rate > 45 && { _rate < 120 }, _rate] call autotest_fnc_check;

        private _base = ["CfgStorm_EffectPresets", "storm_fx_particle_base"] call storm_core_fnc_loadClass;
        ["the preset of the loader is unchanged", count _bare, 4] call autotest_fnc_checkEqual;
        ["the base class as well", [_base get "scope", _base get "cloudlet"], [0, ""]] call autotest_fnc_checkEqual;

        [0] call storm_core_fnc_stop;
        uiSleep 1.5;
        call autotest_helper_fnc_checkNoSources;

        autotest_error = nil;
        storm_core_classCache = nil;
    }],

    ["Several sources, and other particles at night", {
        private _slot = "autotest_bands";
        private _date = date;
        setDate [2035, 6, 21, 12, 0];
        ["it is day", [{ sunOrMoon > 0.5 }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;

        [_slot, "storm_fx_particle_SandBands", 1, 1, 0] call storm_fx_particle_fnc_apply;
        private _entry = storm_fx_particle_sources get _slot;
        private _sources = (_entry select 2) apply { _x select 0 };
        ["12 sources", { !isNull _x } count _sources, 12] call autotest_fnc_checkEqual;
        // [source, place, since when, how long, last model, time of the next one, between two gusts]
        ["at the start they all wait for their gust", { _x select 6 } count (_entry select 2), 12] call autotest_fnc_checkEqual;
        ["every source gets a gust", [{ { _x select 1 isEqualTo [] } count (_entry select 2) == 0 }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["some blow while others pause", [{ { _x select 6 } count (_entry select 2) in [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11] }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
        // the runway is flat
        ([getPosASL player, _entry select 1, 5] call storm_fx_particle_fnc_findWay) params ["_start", "_rise", "_normal", "_seconds"];
        ["a way for a streak: close to the ground", (_start select 2) - getTerrainHeightASL _start < 0.5, _start] call autotest_fnc_check;
        ["a way for a streak: hardly rises on the runway", abs _rise < 0.05, _rise] call autotest_fnc_check;
        ["a way for a streak: long enough, and not longer than asked for", _seconds >= 1.5 && { _seconds <= 5 }, _seconds] call autotest_fnc_check;

        private _models = [];
        for "_i" from 1 to 5 do { _models pushBack (_entry select 2 select 0 select 4); uiSleep 0.3 };
        ["streaks take several models", count (_models arrayIntersect _models) > 1, _models] call autotest_fnc_check;

        private _far = (_entry select 2) select { ((_x select 1) select 2) > -500 && { (_x select 1) distance2D player > 60 } };
        ["all places are around the player", count _far, 0] call autotest_fnc_checkEqual;
        ["particles of the day", _entry param [3, false], false] call autotest_fnc_checkEqual;

        setDate [2035, 6, 21, 0, 0];
        ["it is night", [{ sunOrMoon < 0.5 }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
        [_slot, "storm_fx_particle_SandBands", 1] call storm_fx_particle_fnc_update;
        ["particles of the night", _entry param [3, false], true] call autotest_fnc_checkEqual;

        setDate _date;
        [_slot] call storm_fx_particle_fnc_remove;
        ["all sources are gone", [{ { !isNull _x } count _sources == 0 }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
    }],

    // setParticleClass on a running source doesn't change particleFSNtieth: a night class with another picture or sheet
    // split shows the whole Universal sheet
    ["Night classes keep the picture of the day", {
        private _presets = "getText (_x >> 'effect') == 'particle' && { getText (_x >> 'cloudletNight') != '' }" configClasses (configFile >> "CfgStorm_EffectPresets");
        ["presets with a night class", count _presets > 0, count _presets] call autotest_fnc_check;
        {
            private _day = configFile >> "CfgCloudlets" >> getText (_x >> "cloudlet");
            private _night = configFile >> "CfgCloudlets" >> getText (_x >> "cloudletNight");
            private _name = configName _x;
            [_name + ": night class exists", isClass _night, getText (_x >> "cloudletNight")] call autotest_fnc_check;
            [_name + ": same picture", toLowerANSI getText (_night >> "particleShape"), toLowerANSI getText (_day >> "particleShape")] call autotest_fnc_checkEqual;
            [_name + ": same sheet split", getNumber (_night >> "particleFSNtieth"), getNumber (_day >> "particleFSNtieth")] call autotest_fnc_checkEqual;
        } forEach _presets;
    }]
]
