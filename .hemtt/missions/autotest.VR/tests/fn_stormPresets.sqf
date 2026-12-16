/*
* Author: Zorn
* The storms that come with the mod (addon presets): every one loads completely, reaches its values and cleans up.
* Also the change between sandstorm and snowstorm, and the storms of the example for mission makers (cfg_example.hpp).
* The other suites use storms of their own, so this is the only one that runs all effects together.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["stormPresets"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

// most live particles of one storm, see "Particle limit" in DESIGN.md
#define PARTICLE_LIMIT 15000

// What every storm has to do at intensity 1, written down here on purpose and not read from the mod:
// [name, weather, overcast, rain, wind, fog density, particles, sound coef, post, skill coef]
autotest_presets_expected = [
    ["Sandstorm",            "Sandstorm",      1, 0, 10,  0.9, ["Branches", "Dust_35", "Dust_100"], 1,   ["CC_Mars_Storm", "FG_Storm", "DB_20"],        0.8],
    ["Sandstorm_Light",      "Sandstorm",      1, 0, 10,  0.9, ["Branches", "Dust_35", "Dust_100"], 1,   ["CC_01", "FG_Storm", "DB_20"],                0.8],
    ["Duststorm_Green",      "Sandstorm",      1, 0, 10,  0.9, ["Branches", "Dust_35", "Dust_100"], 1,   ["CC_Alias", "FG_Storm", "DB_20"],             0.8],
    ["SnowStorm",            "SnowStorm",      1, 1, 7.5, 0.9, ["Snow"],                            1,   ["CC_ColdSnow", "FG_Storm_10", "DB_15"],       0.8],
    ["SnowStorm_lessFog",    "SnowStorm",      1, 1, 7.5, 0.7, ["Snow"],                            1,   ["CC_ColdSnow", "FG_Storm_10", "DB_15"],       0.5],
    ["SnowStorm_Bleak",      "SnowStorm",      1, 1, 7.5, 0.9, ["Snow"],                            1,   ["CC_ColdSnow_Bleak", "FG_Storm_10", "DB_20"], 0.8],
    ["SnowStorm_Calm",       "SnowStorm_Calm", 1, 1, 5,   0.9, ["Snow"],                            0.3, ["CC_ColdSnow", "FG_Storm_10", "DB_15"],       0.8],
    ["SnowStorm_Calm_Bleak", "SnowStorm_Calm", 1, 1, 5,   0.9, ["Snow"],                            0.3, ["CC_ColdSnow_Bleak", "FG_Storm", "DB_20"],    0.8]
];

// slot IDs of an effect that are active right now, sorted
autotest_presets_fnc_slots = {
    params ["_variable"];
    private _slots = keys (missionNamespace getVariable [_variable, createHashMap]);
    _slots sort true;
    _slots
};

// slot IDs a storm should have for the effects with several presets, sorted
autotest_presets_fnc_expectedSlots = {
    params ["_effect", "_presets"];
    private _slots = _presets apply { format ["%1_storm_fx_%1_%2", _effect, _x] };
    _slots sort true;
    _slots
};

// presets that are listed in a storm, and how many of them core can use
autotest_presets_fnc_count = {
    params ["_storm"];
    private _preset = ["CfgStorm_Presets", _storm] call storm_core_fnc_getPreset;
    private _listed = 0;
    { if ( _y isEqualType createHashMap ) then { _listed = _listed + count (_y getOrDefault ["presets", []]) } } forEach _preset;
    [_listed, count ([_storm] call storm_core_fnc_getStormSlots)]
};

// live particles of a storm at intensity 1
autotest_presets_fnc_particles = {
    params ["_storm"];
    private _sum = 0;
    {
        _y params ["_effect", "_effectPreset", "_coef"];
        if ( _effect isNotEqualTo "particle" ) then { continue };
        private _values = ["CfgStorm_EffectPresets", _effectPreset] call storm_core_fnc_getPreset;
        private _lifeTime = getNumber (configFile >> "CfgCloudlets" >> (_values get "cloudlet") >> "lifeTime");
        _sum = _sum + _lifeTime / (_values get "interval") * _coef;
    } forEach ([_storm] call storm_core_fnc_getStormSlots);
    round _sum
};

// what the game has before a storm. Overcast and rain come from the baseline of the effect, because the game changes them on its own
autotest_presets_fnc_remember = {
    createHashMapFromArray [ ["rainParams", rainParams], ["fog", fogParams] ]
};

autotest_presets_fnc_createUnit = {
    private _unit = createGroup [west, true] createUnit ["B_Soldier_F", [100, 100, 0], [], 20, "NONE"];
    _unit setSkill ["spotDistance", 0.8];
    _unit
};

// everything of every effect is gone, and weather, fog and AI are as before
autotest_presets_fnc_checkClean = {
    params ["_before", "_unit"];
    [8] call autotest_helper_fnc_checkClean;

    // right away, the game can start its own rain again later
    private _rain = storm_fx_weather_baseline get "rain";
    ["rain as before", [{ abs (rain - _this) < 0.1 }, 5, _rain] call autotest_fnc_waitFor, format ["%1, before %2", rain, _rain]] call autotest_fnc_check;
    private _overcast = storm_fx_weather_baseline get "overcast";
    ["clouds move back", abs (overcastForecast - _overcast) < 0.02, format ["%1, before %2", overcastForecast, _overcast]] call autotest_fnc_check;
    ["rain parameters as before", rainParams, _before get "rainParams"] call autotest_fnc_checkEqual;
    ["fog as before", abs (fog - ((_before get "fog") select 0)) < 0.02, format ["%1, before %2", fogParams, _before get "fog"]] call autotest_fnc_check;

    // the AI is restored for at least 5 seconds, and the temperature needs at least 5 as well.
    // Only the weather baseline stays until the clouds are back
    private _fnc_left = {
        private _left = allVariables missionNamespace apply { toLowerANSI _x } select {
            (_x select [0, 9]) isEqualTo "storm_fx_"
            && { !("_fnc_" in _x) }
            && { !("_set_" in _x) }
            && { !(_x in ["storm_fx_weather_baseline", "storm_fx_weather_lastend"]) }
            && { !isNil { missionNamespace getVariable _x } }
        };
        _left sort true;
        _left
    };
    [{ call (_this select 0) isEqualTo [] }, 25, [_fnc_left]] call autotest_fnc_waitFor;
    ["no effect has left a variable", call _fnc_left, []] call autotest_fnc_checkEqual;

    ["no particle source left", allMissionObjects "#particlesource", []] call autotest_fnc_checkEqual;
    ["no sound left", allMissionObjects "#soundonvehicle", []] call autotest_fnc_checkEqual;
    private _jip = ["storm_core_update", "storm_fx_weather_rainParams", "storm_fx_weather_localValues"] select { !isNil { cba_events_eventNamespaceJIP getVariable _x } };
    ["no JIP event left from any effect", _jip, []] call autotest_fnc_checkEqual;

    ["skill of the AI as before", abs ((_unit skill "spotDistance") - 0.8) < 0.001, _unit skill "spotDistance"] call autotest_fnc_check;
};

// all effects of a storm are at their values for an intensity
autotest_presets_fnc_checkValues = {
    params ["_expected", "_intensity", "_before", "_unit"];
    _expected params ["_name", "_weather", "_overcast", "_rain", "_wind", "_fog", "_particles", "_soundCoef", "_post", "_skillCoef"];

    private _slots = storm_core_state get "slots";
    private _got = [_slots get "weather", _slots get "ai_skill"] apply { (_x select 1) };
    ["weather and AI presets", _got, ["storm_fx_weather_" + _weather, "storm_fx_ai_skill_reducedVisibility"]] call autotest_fnc_checkEqual;

    // the values the effect has calculated, then those of the game
    private _baseline = storm_fx_weather_baseline;
    private _target = storm_fx_weather_transition get "target";
    {
        _x params ["_key", "_value"];
        private _base = _baseline get _key;
        private _should = _base + (_value - _base) * _intensity;
        [_key + " at the target", abs ((_target get _key) - _should) < 0.01, format ["got %1, expected %2", _target get _key, _should]] call autotest_fnc_check;
    } forEach [["overcast", _overcast], ["rain", _rain]];
    ["clouds move to the target", abs (overcastForecast - (_target get "overcast")) < 0.02, format ["%1, expected %2", overcastForecast, _target get "overcast"]] call autotest_fnc_check;

    // the rain of the game follows with some seconds delay
    private _rainReached = [{ abs (rain - _this) < 0.15 }, 10, _target get "rain"] call autotest_fnc_waitFor;
    ["rain or snow in the game", _rainReached, format ["%1, expected %2", rain, _target get "rain"]] call autotest_fnc_check;

    private _baseWind = vectorMagnitude (_baseline get "wind");
    private _windSpeed = _baseWind + (_wind - _baseWind) * _intensity;
    ["wind at the target", abs (vectorMagnitude (_target get "wind") - _windSpeed) < 0.01, format ["got %1 m/s, expected %2", vectorMagnitude (_target get "wind"), _windSpeed]] call autotest_fnc_check;
    // with gusts, the game goes up to 40 % above the wind that was set: see "Wind and gusts" in WEATHER-ENGINE.md
    private _windReached = [{ private _speed = vectorMagnitude wind; _speed > 0.7 * _this && { _speed < 1.5 * _this } }, 5, _windSpeed] call autotest_fnc_waitFor;
    ["wind in the game", _windReached, format ["%1 m/s, set %2", vectorMagnitude wind, _windSpeed]] call autotest_fnc_check;

    private _fogBase = storm_fx_weather_fogBaseline select 0;
    private _fogValue = _fogBase + (_fog - _fogBase) * _intensity;
    private _fogReached = [{ abs ((fogParams select 0) - _this) < 0.02 }, 8, _fogValue] call autotest_fnc_waitFor;
    ["fog in the game", _fogReached, format ["%1, expected %2", fogParams, _fogValue]] call autotest_fnc_check;
    ["the same fog at every altitude", (storm_fx_weather_fog get "preset") select 1, 0] call autotest_fnc_checkEqual;

    private _snow = _rain > 0;
    ["snow instead of rain", (rainParams select 15) || { !_snow }, rainParams] call autotest_fnc_check;
    if ( !_snow ) then { ["rain parameters aren't touched", rainParams, _before get "rainParams"] call autotest_fnc_checkEqual };

    ["particles", ["storm_fx_particle_sources"] call autotest_presets_fnc_slots, ["particle", _particles] call autotest_presets_fnc_expectedSlots] call autotest_fnc_checkEqual;
    ["one source per preset in the game", count allMissionObjects "#particlesource", count _particles] call autotest_fnc_checkEqual;

    ["sounds", ["storm_fx_sound_slots"] call autotest_presets_fnc_slots, ["sound", ["WindBursts", "WindLong"]] call autotest_presets_fnc_expectedSlots] call autotest_fnc_checkEqual;
    private _soundIntensity = (values storm_fx_sound_slots) apply { _x get "intensity" };
    private _soundWrong = _soundIntensity select { abs (_x - _soundCoef * _intensity) > 0.01 };
    ["sounds have their own intensity", _soundWrong, []] call autotest_fnc_checkEqual;

    private _looks = ["post_colorcorrections_0", "post_filmgrain_0", "post_dynamicblur_0"] apply { (_slots getOrDefault [_x, ["", ""]]) select 1 };
    ["post-processing", _looks, _post apply { "storm_fx_post_" + _x }] call autotest_fnc_checkEqual;
    private _handles = values storm_fx_post_handles apply { _x select 1 };
    ["post-processing has arrived", [{ _this findIf { !ppEffectCommitted _x } isEqualTo -1 }, 3, _handles] call autotest_fnc_waitFor] call autotest_fnc_check;

    // spotDistance has the factor 0.1
    private _skill = 0.8 * (1 - 0.9 * _skillCoef * _intensity);
    private _skillReached = [{ abs (((_this select 0) skill "spotDistance") - (_this select 1)) < 0.011 }, 5, [_unit, _skill]] call autotest_fnc_waitFor;
    ["skill of the AI", _skillReached, format ["%1, expected %2", _unit skill "spotDistance", _skill]] call autotest_fnc_check;
};


private _tests = [
    ["All storms are there and complete", {
        // the suites before this one leave their own storms in the cache
        storm_core_classCache = nil;

        private _names = autotest_presets_expected apply { "storm_presets_" + (_x select 0) };
        private _inMod = "getNumber (_x >> 'scope') == 2" configClasses (configFile >> "CfgStorm_Presets") apply { configName _x };
        ["all storms of the mod have a test", _inMod select { (_x select [0, 14]) == "storm_presets_" && { !(_x in _names) } }, []] call autotest_fnc_checkEqual;

        private _list = createHashMapFromArray (["CfgStorm_Presets"] call storm_core_fnc_listPresets);
        {
            private _displayName = _list getOrDefault [_x, ""];
            [_x + ": has a name for the lists", _displayName isNotEqualTo "" && { _displayName isNotEqualTo _x } && { !("STR_" in _displayName) }, _displayName] call autotest_fnc_check;

            // core writes a warning to the log for everything that it skips
            ([_x] call autotest_presets_fnc_count) params ["_listed", "_usable"];
            [_x + ": no preset is skipped", _usable, _listed] call autotest_fnc_checkEqual;

            private _particles = [_x] call autotest_presets_fnc_particles;
            [_x + ": within the particle limit", _particles > 0 && { _particles <= PARTICLE_LIMIT }, _particles] call autotest_fnc_check;
        } forEach _names;

        private _displayNames = _names apply { _list getOrDefault [_x, ""] };
        ["all names are different", count (_displayNames arrayIntersect _displayNames), count _names] call autotest_fnc_checkEqual;
        ["the base class can't be used", "storm_presets_base" in _list, false] call autotest_fnc_checkEqual;
    }],

    ["Warnings about clouds", {
        {
            _x params ["_name", "", "", "_rain"];
            private _warnings = ["storm_presets_" + _name, 600, 1, 0] call storm_core_fnc_getWarnings;
            [format ["%1 from a clear sky: %2", _name, ["none", "one"] select (_rain > 0)], count _warnings, parseNumber (_rain > 0)] call autotest_fnc_checkEqual;
        } forEach autotest_presets_expected;
    }]
];

// one test per storm, so a problem in one doesn't hide the others
{
    _tests pushBack [format ["%1: starts, reaches its values, cleans up", _x select 0], compile format ["
        private _expected = autotest_presets_expected select %1;
        private _before = call autotest_presets_fnc_remember;
        private _unit = call autotest_presets_fnc_createUnit;

        ['storm_presets_' + (_expected select 0), 6, 1] call storm_core_fnc_request;
        uiSleep 7;
        [_expected, 1, _before, _unit] call autotest_presets_fnc_checkValues;

        [6] call storm_core_fnc_stop;
        uiSleep 5;
        [_before, _unit] call autotest_presets_fnc_checkClean;
        deleteVehicle _unit;
    ", _forEachIndex], 90];
} forEach autotest_presets_expected;

_tests append [
    ["Sandstorm to snowstorm and back", {
        private _sand = autotest_presets_expected select 0;
        private _snow = autotest_presets_expected select 3;
        private _before = call autotest_presets_fnc_remember;
        private _unit = call autotest_presets_fnc_createUnit;

        ["storm_presets_Sandstorm", 4, 0.8] call storm_core_fnc_request;
        uiSleep 6;
        private _handles = values storm_fx_post_handles apply { _x select 1 };
        private _helpers = values storm_fx_sound_slots apply { _x get "helper" };

        ["storm_presets_SnowStorm", 9, 0.6] call storm_core_fnc_request;
        uiSleep 4.5;
        ["halfway: particles of both storms", ["storm_fx_particle_sources"] call autotest_presets_fnc_slots, ["particle", ["Branches", "Dust_35", "Dust_100", "Snow"]] call autotest_presets_fnc_expectedSlots] call autotest_fnc_checkEqual;
        uiSleep 6;
        [_snow, 0.6, _before, _unit] call autotest_presets_fnc_checkValues;
        ["the effects on the screen go on", values storm_fx_post_handles apply { _x select 1 }, _handles] call autotest_fnc_checkEqual;
        ["the sounds go on", values storm_fx_sound_slots apply { _x get "helper" }, _helpers] call autotest_fnc_checkEqual;

        ["storm_presets_Sandstorm", 9, 1] call storm_core_fnc_request;
        uiSleep 10.5;
        ["rain parameters of the mission are back", rainParams, _before get "rainParams"] call autotest_fnc_checkEqual;
        [_sand, 1, _before, _unit] call autotest_presets_fnc_checkValues;

        [6] call storm_core_fnc_stop;
        uiSleep 5;
        [_before, _unit] call autotest_presets_fnc_checkClean;
        deleteVehicle _unit;
    }, 120],

    ["Example for mission makers", {
        {
            _x params ["_storm", "_count"];
            [_storm + ": all presets can be used", [_storm] call autotest_presets_fnc_count, [_count, _count]] call autotest_fnc_checkEqual;
        } forEach [ ["myMission_WhiteOut", 8], ["myMission_DustOnly", 3] ];

        private _fog = ["CfgStorm_EffectPresets", "myMission_fog_WhiteOut"] call storm_core_fnc_getPreset;
        ["own fog: changed value and inherited ones", [_fog get "value", _fog get "decay", _fog get "dynamic"], [1, 0, 0]] call autotest_fnc_checkEqual;
        private _post = ["CfgStorm_EffectPresets", "myMission_post_Dark"] call storm_core_fnc_getPreset;
        ["own colours: changed value", _post get "brightness", 0.6] call autotest_fnc_checkEqual;
        ["own colours: complete", [_post] call storm_fx_post_fnc_isComplete] call autotest_fnc_check;

        private _slots = ["myMission_WhiteOut"] call storm_core_fnc_getStormSlots;
        ["own fog is used",                         (_slots get "fog") select 1,                     "myMission_fog_WhiteOut"                     ] call autotest_fnc_checkEqual;
        ["own colours are used",                    (_slots get "post_colorcorrections_0") select 1, "myMission_post_Dark"                        ] call autotest_fnc_checkEqual;
        ["changed coef, inherited list",            _slots get "ai_skill",                           ["ai_skill", "storm_fx_ai_skill_reducedVisibility", 1]] call autotest_fnc_checkEqual;
        ["the rest is as in the storm of the mod",  (_slots get "weather") select 1,                 "storm_fx_weather_SnowStorm"                 ] call autotest_fnc_checkEqual;

        private _before = call autotest_presets_fnc_remember;
        private _unit = call autotest_presets_fnc_createUnit;
        ["myMission_WhiteOut", 4, 1] call storm_core_fnc_request;
        uiSleep 5;
        ["fog of the mission preset", [{ abs ((fogParams select 0) - 1) < 0.02 }, 8] call autotest_fnc_waitFor, fogParams] call autotest_fnc_check;

        ["myMission_DustOnly", 4, 1] call storm_core_fnc_request;
        uiSleep 6;
        ["only what is in the list", keys (storm_core_state get "slots") select { !((_x select [0, 8]) in ["particle", "sound_st"]) && { ((storm_core_state get "slots") get _x) select 3 > 0 } }, []] call autotest_fnc_checkEqual;

        [4] call storm_core_fnc_stop;
        uiSleep 4;
        [_before, _unit] call autotest_presets_fnc_checkClean;
        deleteVehicle _unit;

        // what the first storm changed goes back to the baseline when the second one doesn't use it. Nothing for later suites
        storm_fx_weather_baseline = nil;
        storm_fx_weather_lastEnd = nil;
    }, 90]
];

_tests
