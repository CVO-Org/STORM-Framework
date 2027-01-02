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

// m/s of the storm's own gusts for each m/s of wind, at gusts 1. See "Gusts" in DESIGN.md
#define GUST_FACTOR 0.4
// m/s that the wind in the game can be above the one that was set and the gusts: a gust of the engine from before the storm
// and the delay of setWind. See "Wind and gusts" in WEATHER-ENGINE.md
#define WIND_EXTRA 2.5

// the streamers of a storm, also with its modifiers. The others have none
autotest_presets_blowing = createHashMapFromArray [
    ["Sandstorm", "SandStreamers"], ["Snowstorm", "SnowStreamers"], ["Whiteout", "SnowStreamers"], ["GroundBlizzard", "SnowStreamers"]
];
// the same for the plumes
autotest_presets_plumes = createHashMapFromArray [["Sandstorm", "SandPlumes"], ["GroundBlizzard", "SnowPlumes"]];

// What every storm has to do at intensity 1, written down here on purpose and not read from the mod:
// [name, weather, overcast, rain, wind, view distance in the fog, particles, sound coef, post, skill coef,
//  optional: sounds, post coef, blink [[preset, coef]], lightning [[preset, coef], ...], interference [[preset, coef]],
//  debris [[preset, coef]], fires [[preset, coef]]]
// Which storms have streamers and plumes is in autotest_presets_blowing and autotest_presets_plumes
// "" is something the storm doesn't change. The name can have modifiers: "storm + modifier". The fog is the view distance in metres
autotest_presets_expected = [
    // a storm without modifiers, then once with each of its modifiers
    ["Sandstorm",               "Sandstorm", 1, 0, 15, 30, ["Dust_35", "Dust_High", "SandGrains"], 1, ["CC_Mars_Storm", "FG_Storm", "DB_20"], 1, ["WindBursts"], 1, [["Sand", 1]], [], [], [["Debris", 0.3]]],
    ["Sandstorm + LessFog",     "Sandstorm", 1, 0, 15, 100, ["Dust_35", "Dust_High", "SandGrains"], 1, ["CC_Mars_Storm", "FG_Storm", "DB_20"], 1, ["WindBursts"], 1, [["Sand", 1]], [], [], [["Debris", 0.3]]],
    ["Sandstorm + Red",         "Sandstorm", 1, 0, 15, 30, ["Dust_35", "Dust_High", "SandGrains"], 1, ["CC_Sand_Red", "FG_Storm", "DB_20"], 1, ["WindBursts"], 1, [["Sand", 1]], [], [], [["Debris", 0.3]]],
    ["Sandstorm + Yellow",      "Sandstorm", 1, 0, 15, 30, ["Dust_35", "Dust_High", "SandGrains"], 1, ["CC_Sand_Yellow", "FG_Storm", "DB_20"], 1, ["WindBursts"], 1, [["Sand", 1]], [], [], [["Debris", 0.3]]],
    ["Sandstorm + Brown",       "Sandstorm", 1, 0, 15, 30, ["Dust_35", "Dust_High", "SandGrains"], 1, ["CC_Sand_Brown", "FG_Storm", "DB_20"], 1, ["WindBursts"], 1, [["Sand", 1]], [], [], [["Debris", 0.3]]],
    ["Sandstorm + Green",       "Sandstorm", 1, 0, 15, 30, ["Dust_35", "Dust_High", "SandGrains"], 1, ["CC_Alias", "FG_Storm", "DB_20"], 1, ["WindBursts"], 1, [["Sand", 1]], [], [], [["Debris", 0.3]]],
    ["Sandstorm + Pale",        "Sandstorm", 1, 0, 15, 30, ["Dust_35", "Dust_High", "SandGrains"], 1, ["CC_01", "FG_Storm", "DB_20"], 1, ["WindBursts"], 1, [["Sand", 1]], [], [], [["Debris", 0.3]]],
    ["Sandstorm + Drift",       "Sandstorm", 1, 0, 15, 55, ["SandGrains", "Dust_Cloud_Own", "Dust_Cloud_Own_2", "Dust_Cloud_Own_3", "Dust_Cloud_Own_4", "Dust_Cloud_Own_High"], 1, ["CC_Mars_Storm", "FG_Storm", "DB_20"], 1, ["WindBursts"], 1, [["Sand", 1]], [], [], [["Debris", 0.3]]],
    ["Sandstorm + Thunder",     "Sandstorm", 1, 0, 15, 30, ["Dust_35", "Dust_High", "SandGrains"], 1, ["CC_Mars_Storm", "FG_Storm", "DB_20"], 1, ["WindBursts"], 1, [["Sand", 1]], [["Approaching", 1]], [["Light", 0.5]], [["Debris", 0.3]]],
    ["Snowstorm",               "SnowStorm", 1, 1, 7.5, 13, ["Snow", "SnowHaze", "SnowHaze_High"], 1, ["CC_ColdSnow", "FG_Storm_10", "DB_15"], 1, ["WindBursts"], 1, [["Snow", 1]]],
    ["Snowstorm + LessFog",     "SnowStorm", 1, 1, 7.5, 45, ["Snow", "SnowHaze", "SnowHaze_High"], 1, ["CC_ColdSnow", "FG_Storm_10", "DB_15"], 1, ["WindBursts"], 1, [["Snow", 1]]],
    ["Snowstorm + Bleak",       "SnowStorm", 1, 1, 7.5, 13, ["Snow", "SnowHaze", "SnowHaze_High"], 1, ["CC_ColdSnow_Bleak", "FG_Storm_10", "DB_15"], 1, ["WindBursts"], 1, [["Snow", 1]]],
    ["Snowstorm + Thunder",     "SnowStorm", 1, 1, 7.5, 13, ["Snow", "SnowHaze", "SnowHaze_High"], 1, ["CC_ColdSnow", "FG_Storm_10", "DB_15"], 1, ["WindBursts"], 1, [["Snow", 1]], [["Approaching", 1], ["NonLethal_Frequent", 1]], [["Light", 0.3]]],
    ["CalmSnowfall",            "SnowStorm_Calm", 1, 1, 5, 13, ["Snow"], 0.3, ["CC_ColdSnow", "FG_Storm_10", "DB_15"], 1, ["WindBursts"], 1, [["Snow", 0.3]]],
    ["CalmSnowfall + Bleak",    "SnowStorm_Calm", 1, 1, 5, 13, ["Snow"], 0.3, ["CC_ColdSnow_Bleak", "FG_Storm_10", "DB_15"], 1, ["WindBursts"], 1, [["Snow", 0.3]]],
    ["Whiteout",                "SnowStorm", 1, 1, 7.5, 13, ["Snow", "SnowHaze", "SnowHaze_High", "SnowBurst_35"], 1, ["CC_ColdSnow", "FG_Storm_10", "DB_20"], 1, ["WindBursts"], 1, [["Snow", 1]], []],

    ["DustHaze",                "", "", "", "", 350, ["Dust_50", "Dust_High", "HeatShimmer"], 0, ["CC_01", "FG_Basic", ""], 0.5, [], 0.5, [["Sand", 0.3]], []],
    ["Heatwave",                "Heatwave", 0, 0, 1.5, "", ["HeatShimmer"], 0, ["CC_Heat", "", ""], 0, [], 1, [], []],
    ["GroundBlizzard",          "GroundBlizzard", "", 0, 12, 130, ["SnowHaze"], 1, ["CC_ColdSnow", "FG_Storm_10", ""], 1, ["WindBursts"], 1, [["Snow", 1]], []],
    ["IceFog",                  "IceFog", "", 0, 0, 55, ["FrostMist", "IceCrystals"], 0, ["CC_IceFog", "FG_Basic", ""], 1, [], 1, [], []],
    ["Thunderstorm",            "Thunderstorm", 1, 1, 8, 350, ["Leaves", "Twigs", "RainSplash"], 1, ["CC_ColdSnow_Bleak", "", ""], 0.5, ["WindBursts"], 1, [], [["Approaching", 1], ["Lethal_Rare", 1]], [["Light", 0.3]], [["Debris", 0.2]]],
    ["Gale",                    "Gale", 0.7, 0, 18, "", ["Leaves", "Leaves_Dry", "Twigs"], 1, ["", "", ""], 0.2, ["WindBursts"], 1, [["Wind", 1]], [], [], [["Debris", 0.5]]],
    ["DenseFog",                "DenseFog", 0.8, 0, "", 25, [], 0, ["CC_Muted_Pale_Blue", "", ""], 1, [], 1, [], []],
    ["Hailstorm",               "Hailstorm", 1, 0.4, 8, 350, ["Hail", "Hail_Large"], 1, ["CC_ColdSnow_Bleak", "", ""], 0.5, ["AmbienceHail", "WindBursts"], 1, [["Wind", 1]], [["Approaching", 0.3]]],
    ["Hailstorm + Severe",      "Hailstorm", 1, 0.4, 8, 350, ["Hail", "Hail_Large"], 1, ["CC_ColdSnow_Bleak", "", ""], 0.5, ["AmbienceHail", "WindBursts"], 1, [["Wind", 1]], [["Approaching", 0.3]], [], [["Hailstones", 1]]],
    ["Monsoon",                 "Monsoon", 1, 1, 2, 130, ["RainSplash"], 0, ["CC_Monsoon", "", "DB_05"], 0.8, [], 1, [], [["Distant", 0.5]]],
    ["AshRain",                 "AshRain", 1, 0, 3, 55, ["Ash"], 0.3, ["CC_Ash", "FG_Storm", ""], 1, [], 1, [["Sand", 1]], [["Distant", 0.5]], [["Light", 0.3]], [["Rocks", 1], ["Rocks_Large", 1]]],
    ["Armageddon",              "Armageddon", 1, 0, 6, 350, ["Ash", "Embers"], 0.5, ["CC_Armageddon", "FG_Storm", ""], 0.5, ["WindBursts"], 1, [["Sand", 0.25]], [["Distant", 1], ["NonLethal_Frequent", 1]], [["Light", 0.5]], [["Armageddon", 1], ["Armageddon_Large", 1]]],
    ["Armageddon + Severe",     "Armageddon", 1, 0, 6, 350, ["Ash", "Embers"], 0.5, ["CC_Armageddon", "FG_Storm", ""], 0.5, ["WindBursts"], 1, [["Sand", 0.25]], [["Distant", 1], ["NonLethal_Frequent", 1]], [["Light", 0.5]], [["Armageddon", 1], ["Armageddon_Dangerous", 1], ["Armageddon_Large", 1], ["Armageddon_Large_Dangerous", 1]]],
    ["MeteorShower",            "ClearSky", 0, 0, 0, "", [], 0, ["", "", ""], 0, [], 1, [], [], [], [["Meteors", 1]]],
    ["MeteorShower + Severe",   "ClearSky", 0, 0, 0, "", [], 0, ["", "", ""], 0, [], 1, [], [], [], [["Meteors", 1], ["Meteors_Dangerous", 1]]],
    ["NuclearFallout",          "NuclearFallout", 0.8, 0, 2, 130, ["Ash_Light"], 0, ["CC_Fallout", "FG_Storm", ""], 0.8, [], 1, [["Sand", 0.5]], [], [["Light", 0.5]]],
    ["IonStorm",                "Sandstorm", 1, 0, 15, 130, [], 1, ["CC_Frosted_Blue_Purple", "FG_Storm_02", ""], 0.8, [], 1, [], [["Distant", 1], ["Lethal", 1], ["NonLethal_Frequent", 1]], [["Heavy", 1]]],
    ["WildfireSmoke",           "WildfireSmoke", "", 0, 6, 55, ["Smoke_50", "Smoke_100", "Smoke_High", "Ash_Glowing", "Sparks", "Sparks_Soft"], 0, ["CC_Wildfire", "FG_Basic", ""], 1, [], 1, [["Sand", 1]], [], [], [], [["Wildfire", 1]]],
    ["Firestorm",               "Firestorm", "", 0, 10, 350, ["Smoke_100", "Ash_Glowing", "Sparks", "Sparks_Soft"], 0.7, ["CC_Firestorm", "FG_Basic", ""], 0.7, ["WindBursts"], 1, [["Sand", 0.5]], [["Distant", 1], ["Dry", 1]], [], [], [["Firestorm", 1]]],
    // last, because of its strong wind
    ["Hurricane",          "Hurricane",      1,   1,   30,  55, ["Branches", "Leaves", "RainSplash"],              1,   ["CC_ColdSnow_Bleak", "FG_Storm", "DB_20"], 1,   ["WindBursts"], 1,   [["Wind", 1]], [["Approaching", 1], ["NonLethal_Frequent", 1]], [["Light", 0.3]], [["Debris", 1]]]
];

// [effect preset, target intensity] of an effect in the running storm, sorted
autotest_presets_fnc_targets = {
    params ["_effect"];
    private _targets = values (storm_core_state get "slots") select { (_x select 0) == _effect && { (_x select 3) > 0 } } apply { [_x select 1, _x select 3] };
    _targets sort true;
    _targets
};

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
    // all sounds of the storms but the hail are those of the wind
    private _slots = _presets apply { format ["%1_storm_%2_%3", _effect, ["presets", "fx_wind"] select (_effect isEqualTo "sound" && { _x isNotEqualTo "AmbienceHail" }), _x] };
    _slots sort true;
    _slots
};

// "storm + modifier" -> [storm, [modifier]]
autotest_presets_fnc_split = {
    params ["_name"];
    private _parts = _name splitString "+ ";
    [_parts select 0, _parts select [1, count _parts]]
};

// effect presets that are listed in a storm, and how many of them core can use
autotest_presets_fnc_count = {
    params ["_name"];
    ([_name] call autotest_presets_fnc_split) params ["_storm", "_modifiers"];
    // as in the config, without the checks of core
    private _values = ["CfgStorms", _storm] call storm_core_fnc_getPreset;
    { _values = [_values, (_values get "modifiers") getOrDefault [toLowerANSI _x, createHashMap]] call storm_core_fnc_layStorm } forEach _modifiers;
    // the fog and the wind of most storms are only changed entries of the default preset
    private _listed = { _x params ["_effect", "_entry"]; _entry in _values && { !(_effect in _values) } } count [["fog", "fog_viewdistance"], ["wind", "wind_speed"]];
    {
        private _value = _values getOrDefault [_x, ""];
        // an effect that every storm uses: its default preset counts for a storm that doesn't name the property
        private _effect = ["CfgStorm_Effects", _y] call storm_core_fnc_loadClass;
        if ( !(_x in _values) && { (_effect getOrDefault ["ineverystorm", 0]) isEqualTo 1 } ) then { _value = _effect getOrDefault ["defaultpreset", ""] };
        if ( _value isEqualType createHashMap ) then { _value = values _value select { _x isEqualType "" } };
        if ( _value isEqualType "" ) then { _value = [_value] - [""] };
        _listed = _listed + count _value;
    } forEach ([] call storm_core_fnc_getProperties);
    [_listed, count ([_storm, _modifiers] call storm_core_fnc_getStormSlots)]
};

// live particles of a storm at intensity 1
autotest_presets_fnc_particles = {
    params ["_name"];
    private _sum = 0;
    {
        _y params ["_effect", "_effectPreset", "_coef"];
        if ( _effect isEqualTo "plumes" ) then {
            // around one group: all spots, with the pauses between two bursts
            private _preset = [_effectPreset] call storm_fx_blowing_fnc_getValues;
            private _kinds = [];
            { _kinds pushBack [_x, _y get "share"] } forEach (_preset get "kinds");
            if ( _kinds isEqualTo [] ) then { _kinds = [["", 1]] };
            private _shares = 0;
            { _shares = _shares + (_x select 1) } forEach _kinds;
            private _spotTime = (_preset get "bursttime") / ((_preset get "bursttime") + (_preset get "pausetime"));
            {
                _x params ["_kind", "_share"];
                private _values = [_effectPreset, _kind] call storm_fx_blowing_fnc_getValues;
                private _lifeTime = getNumber (configFile >> "CfgCloudlets" >> (_values get "cloudlet") >> "lifeTime");
                _sum = _sum + (_preset get "spots") * _share / _shares * _lifeTime / (_values get "spotinterval") * _spotTime * _coef;
            } forEach _kinds;
            continue;
        };
        if ( _effect isNotEqualTo "particle" ) then { continue };
        private _values = ["CfgStorm_EffectPresets", _effectPreset] call storm_core_fnc_getPreset;
        private _lifeTime = getNumber (configFile >> "CfgCloudlets" >> (_values get "cloudlet") >> "lifeTime");
        _sum = _sum + _lifeTime / (_values get "interval") * _coef;
    } forEach (([_name] call autotest_presets_fnc_split) call storm_core_fnc_getStormSlots);
    round _sum
};

// what the game has before a storm. Overcast and rain come from the baseline of the effect, because the game changes them on its own
autotest_presets_fnc_remember = {
    createHashMapFromArray [ ["rainParams", rainParams], ["fog", fogParams] ]
};

autotest_presets_fnc_createUnit = {
    // as strong as the effects that follow the wind can get, so only the storm decides. The wind itself takes its time
    [60] call autotest_helper_fnc_windSignal;
    private _unit = createGroup [west, true] createUnit ["B_Soldier_F", autotest_base vectorAdd [50, 50, 0], [], 20, "NONE"];
    _unit setSkill ["spotDistance", 0.8];
    // some storms have lethal strikes
    _unit allowDamage false;
    player allowDamage false;
    _unit
};

// everything of every effect is gone, and weather, fog and AI are as before
autotest_presets_fnc_checkClean = {
    params ["_before", "_unit", ["_hasWeather", true], ["_hasWind", true]];
    [] call autotest_helper_fnc_windSignal;
    // also takes away the marks on the ground, which would stay for up to 10 minutes
    [8] call autotest_helper_fnc_checkClean;
    // What a strike has set on fire goes on for up to 3 minutes after the storm. Only now: until the storm has ended, a strike can start
    // another fire. The lightning suite lets a fire end by itself
    { [_x select 0, true] call storm_fx_lightning_fnc_extinguish } forEach +(missionNamespace getVariable ["storm_fx_lightning_fires", []]);

    // right away, the game can start its own rain again later
    if ( _hasWeather ) then {
        private _rain = storm_fx_weather_baseline get "rain";
        ["rain as before", [{ abs (rain - _this) < 0.1 }, 5, _rain] call autotest_fnc_waitFor, format ["%1, before %2", rain, _rain]] call autotest_fnc_check;
        private _overcast = storm_fx_weather_baseline get "overcast";
        ["clouds move back", abs (overcastForecast - _overcast) < 0.02, format ["%1, before %2", overcastForecast, _overcast]] call autotest_fnc_check;
    };
    if ( _hasWind ) then {
        private _gusts = storm_fx_wind_baseline get "gusts";
        ["the engine's gusts as before", [{ abs (gusts - _this) < 0.01 }, 2, _gusts] call autotest_fnc_waitFor, format ["%1, before %2", gusts, _gusts]] call autotest_fnc_check;
    };
    ["rain parameters as before", rainParams, _before get "rainParams"] call autotest_fnc_checkEqual;
    ["fog as before", abs (fog - ((_before get "fog") select 0)) < 0.02, format ["%1, before %2", fogParams, _before get "fog"]] call autotest_fnc_check;

    // the AI is restored for at least 5 seconds, and the temperature needs at least 5 as well.
    // Only the weather from before the storm stays until the clouds are back, and the wind from before it for a storm that follows
    private _fnc_left = {
        private _left = allVariables missionNamespace apply { toLowerANSI _x } select {
            private _name = _x;
            ["storm_fx_", "storm_core_particle_", "storm_core_sound_", "storm_core_post_"] findIf { (_name find _x) isEqualTo 0 } > -1
            && { !("_fnc_" in _x) }
            && { !("_set_" in _x) }
            // the wind can be heard without a storm as well
            && { !(_x in ["storm_fx_weather_baseline", "storm_fx_weather_lastend", "storm_fx_wind_baseline", "storm_fx_wind_lastend", "storm_fx_wind_sound"]) }
            // the birds are there without a storm as well, their own suites check what they leave
            && { (_x find "storm_fx_avifauna_") isNotEqualTo 0 }
            && { !isNil { missionNamespace getVariable _x } }
        };
        _left sort true;
        _left
    };
    [{ call (_this select 0) isEqualTo [] }, 25, [_fnc_left]] call autotest_fnc_waitFor;
    ["no effect has left a variable", call _fnc_left, []] call autotest_fnc_checkEqual;

    // the spots of the streamers and plumes go with the next run of the server, 2 s later at most
    [{ allMissionObjects "#particlesource" isEqualTo [] }, 3] call autotest_fnc_waitFor;
    // whose source is it? Its class can't be read, so the log says where it is and what still runs
    private _foreign = allMissionObjects "#particlesource";
    if ( _foreign isNotEqualTo [] ) then {
        private _running = (cba_common_perFrameHandlerArray + (missionNamespace getVariable ["cba_common_eachFrameHandlerArray", []])) apply { _x select 0 };
        private _handlers = allVariables missionNamespace select { (_x select [0, 6]) == "storm_" && { "_fnc_" in toLowerANSI _x } && { (missionNamespace getVariable _x) in _running } };
        {
            [format ["source left: %1 at %2 (ASL), %3 m from the player, attached to %4, local %5", _x, getPosASL _x, _x distance player, attachedTo _x, local _x]] call autotest_fnc_log;
        } forEach _foreign;
        [format ["player at %1 (ASL), eyes at %2, over water %3, alive %4, vehicle %5", getPosASL player, eyePos player, surfaceIsWater getPosASL player, alive player, objectParent player]] call autotest_fnc_log;
        uiSleep 5;
        [format ["5 s later: sources %1, loops of STORM %2", allMissionObjects "#particlesource", _handlers]] call autotest_fnc_log;
    };
    ["no particle source left", _foreign, []] call autotest_fnc_checkEqual;
    ["no debris left", allSimpleObjects [] select { _x getVariable ["storm_fx_debris_isDebris", false] }, []] call autotest_fnc_checkEqual;
    // the thunder of the last strike is still heard after the storm: up to 29 s late and 55 s long
    ["no sound left", [{ allMissionObjects "#soundonvehicle" isEqualTo [] }, 90] call autotest_fnc_waitFor] call autotest_fnc_check;
    private _jip = ["storm_core_update", "storm_fx_weather_rainParams", "storm_fx_weather_localValues", "storm_fx_wind_engineGusts"] select { !isNil { cba_events_eventNamespaceJIP getVariable _x } };
    ["no JIP event left from any effect", _jip, []] call autotest_fnc_checkEqual;

    ["skill of the AI as before", abs ((_unit skill "spotDistance") - 0.8) < 0.001, _unit skill "spotDistance"] call autotest_fnc_check;

    // only now: until the storm has faded out, a late strike or rock can still hit the player
    player allowDamage true;
};

// all effects of a storm are at their values for an intensity
autotest_presets_fnc_checkValues = {
    params ["_expected", "_intensity", "_before", "_unit"];
    _expected params ["_name", "_weather", "_overcast", "_rain", "_wind", "_fog", "_particles", "_soundCoef", "_post", "_skillCoef", ["_sounds", ["WindBursts"]], ["_postCoef", 1], ["_blink", []], ["_lightning", []], ["_interference", []], ["_debris", []], ["_fires", []]];

    private _storm = ([_name] call autotest_presets_fnc_split) select 0;
    ([autotest_presets_blowing, autotest_presets_plumes] apply {
        private _preset = _x getOrDefault [_storm, ""];
        [[[_preset, 1]], []] select (_preset isEqualTo "")
    }) params ["_blowing", "_plumes"];

    private _slots = storm_core_state get "slots";
    private _got = [_slots getOrDefault ["weather", ["", ""]], _slots getOrDefault ["ai_skill", ["", ""]]] apply { _x select 1 };
    private _should = [["storm_fx_weather_" + _weather, ""] select (_weather isEqualTo ""), ["storm_fx_skill_reducedVisibility", ""] select (_skillCoef isEqualTo 0)];
    ["weather and AI presets", _got, _should] call autotest_fnc_checkEqual;

    // the values the effect has calculated, then those of the game
    if ( _weather isNotEqualTo "" ) then {
        private _baseline = storm_fx_weather_baseline;
        private _target = storm_fx_weather_transition get "target";
        {
            _x params ["_key", "_value"];
            if ( _value isEqualTo "" ) then { continue };
            private _base = _baseline get _key;
            private _should = _base + (_value - _base) * _intensity;
            [_key + " at the target", abs ((_target get _key) - _should) < 0.01, format ["got %1, expected %2", _target get _key, _should]] call autotest_fnc_check;
        } forEach [["overcast", _overcast], ["rain", _rain]];
        if ( _overcast isNotEqualTo "" ) then {
            ["clouds move to the target", abs (overcastForecast - (_target get "overcast")) < 0.02, format ["%1, expected %2", overcastForecast, _target get "overcast"]] call autotest_fnc_check;
        };

        // the rain of the game follows with some seconds delay
        private _rainReached = [{ abs (rain - _this) < 0.15 }, 10, _target get "rain"] call autotest_fnc_waitFor;
        ["rain or snow in the game", _rainReached, format ["%1, expected %2", rain, _target get "rain"]] call autotest_fnc_check;
    };

    // "": the storm leaves the wind alone
    if ( _wind isNotEqualTo "" ) then {
        private _target = vectorMagnitude (storm_fx_wind_transition get "target");
        private _baseWind = vectorMagnitude (storm_fx_wind_baseline get "wind");
        private _windSpeed = _baseWind + (_wind - _baseWind) * _intensity;
        ["wind at the target", abs (_target - _windSpeed) < 0.01, format ["got %1 m/s, expected %2", _target, _windSpeed]] call autotest_fnc_check;
        // a hurricane needs longer
        private _strong = [{ vectorMagnitude wind >= 0.7 * _this }, 5 max _windSpeed, _windSpeed] call autotest_fnc_waitFor;
        ["wind in the game is strong enough", _strong, format ["%1 m/s, set %2", vectorMagnitude wind, _windSpeed]] call autotest_fnc_check;

        // the storm's own gusts on top, the engine's are off
        private _gusts = storm_fx_wind_transition get "gustTarget";
        private _most = _windSpeed * (1 + GUST_FACTOR * _gusts) + WIND_EXTRA;
        ["wind in the game isn't too strong", vectorMagnitude wind < _most, format ["%1 m/s, set %2, at most %3", vectorMagnitude wind, _windSpeed, _most]] call autotest_fnc_check;
        ["the engine's gusts are off", gusts < 0.01, gusts] call autotest_fnc_check;
    } else {
        ["wind isn't touched", "wind" in _slots, false] call autotest_fnc_checkEqual;
    };

    if ( _fog isNotEqualTo "" ) then {
        private _altitude = storm_fx_fog_transition get "altitude";
        private _fogBefore = [_altitude, storm_fx_fog_baseline] call storm_core_fnc_getVisibility;
        private _fogSight = [_fogBefore, _fog, _intensity] call storm_fx_fog_fnc_mixVisibility;
        private _fogReached = [{ params ["_altitude", "_sight"]; abs (([_altitude] call storm_core_fnc_getVisibility) - _sight) < 0.05 * _sight }, 15, [_altitude, _fogSight]] call autotest_fnc_waitFor;
        ["fog in the game", _fogReached, format ["%1, one sees %2 m, expected %3 m", fogParams, [_altitude] call storm_core_fnc_getVisibility, _fogSight]] call autotest_fnc_check;
        ["the fog has no layers", storm_fx_fog_transition get "decay", 0] call autotest_fnc_checkEqual;
    } else {
        ["fog isn't touched", "fog" in _slots, false] call autotest_fnc_checkEqual;
    };

    // storms that cover the ground: no wet footsteps, also if it was raining before
    private _humidity = createHashMapFromArray [
        ["Heatwave", 0], ["Sandstorm", 0], ["AshRain", 0], ["Armageddon", 0], ["NuclearFallout", 0], ["WildfireSmoke", 0], ["Firestorm", 0],
        ["SnowStorm", 0.25], ["SnowStorm_Calm", 0.25], ["GroundBlizzard", 0.25], ["IceFog", 0.25]
    ] getOrDefault [_weather, -1];
    if ( _humidity >= 0 ) then {
        ["the ground is dry", [{ abs (humidity - _this) < 0.05 }, 3, _humidity] call autotest_fnc_waitFor, format ["%1, expected %2", humidity, _humidity]] call autotest_fnc_check;
    };

    private _snow = _weather in ["SnowStorm", "SnowStorm_Calm"];
    ["snow instead of rain", (rainParams select 15) || { !_snow }, rainParams] call autotest_fnc_check;
    if ( !_snow ) then { ["rain parameters aren't touched", rainParams, _before get "rainParams"] call autotest_fnc_checkEqual };

    ["particles", ["storm_core_particle_sources"] call autotest_presets_fnc_slots, ["particle", _particles] call autotest_presets_fnc_expectedSlots] call autotest_fnc_checkEqual;
    private _expectedSources = 0;
    {
        private _preset = ["CfgStorm_EffectPresets", "storm_presets_" + _x] call storm_core_fnc_getPreset;
        _expectedSources = _expectedSources + (_preset get "sources");
    } forEach _particles;
    // debris has its own sources, for a trail and for the dust, and so have the trees that drop leaves, the strikes that burn,
    // the fires around the players, the streamers and the plumes
    private _sources = [];
    isNil {
        private _others = [];
        { _others append (_x get "sources"); _others append (_x get "bursts") } forEach (missionNamespace getVariable ["storm_fx_debris_objects", []]);
        { _others append ((_y select 1) apply { _x select 0 }) } forEach ((storm_core_placement_client getOrDefault ["leafabscission", createHashMap]) getOrDefault ["shown", createHashMap]);
        { _others append (_x select 1) } forEach (missionNamespace getVariable ["storm_fx_lightning_fires", []]);
        { _others append (_y select 1) } forEach ((storm_core_placement_client getOrDefault ["fires", createHashMap]) getOrDefault ["shown", createHashMap]);
        {
            { _others pushBack (_y select 1 select 0) } forEach ((storm_core_placement_client getOrDefault [_x, createHashMap]) getOrDefault ["shown", createHashMap]);
        } forEach ["streamers", "plumes"];
        _sources = allMissionObjects "#particlesource" - _others;
    };
    // A deleted source is still in the game until the next frame, and bursts end all the time. Afterwards it is null, a real leftover isn't
    private _frame = diag_frameNo;
    waitUntil { diag_frameNo > _frame + 1 };
    _sources = _sources select { !isNull _x };
    ["all sources of the presets in the game, and no others", count _sources, _expectedSources] call autotest_fnc_checkEqual;
    // whose are they? The class of a source can't be read, so the log says which places of the effects are close to it
    if ( count _sources isNotEqualTo _expectedSources ) then {
        isNil {
            private _own = [];
            { _own append ((_y select 2) apply { _x select 0 }) } forEach (missionNamespace getVariable ["storm_core_particle_sources", createHashMap]);
            [format ["%1 sources of the presets, debris %2, strikes that burn %3", count _own, count (missionNamespace getVariable ["storm_fx_debris_objects", []]), count (missionNamespace getVariable ["storm_fx_lightning_fires", []])]] call autotest_fnc_log;
            {
                private _source = _x;
                private _near = [];
                {
                    private _distances = (_y getOrDefault ["list", []]) apply {
                        private _place = _x select 0;
                        if ( _place isEqualType objNull ) then { _place = getPosASL _place };
                        round ((getPosASL _source) vectorDistance _place)
                    };
                    if ( _distances isNotEqualTo [] ) then { _near pushBack format ["%1 %2 m", _x, selectMin _distances] };
                } forEach (missionNamespace getVariable ["storm_core_placement_client", createHashMap]);
                [format ["extra source: %1 at %2 (ASL), %3 m from the player, attached to %4, nearest places: %5", _source, getPosASL _source, round (_source distance player), attachedTo _source, _near joinString ", "]] call autotest_fnc_log;
            } forEach (_sources - _own);
        };
    };

    ["sounds", ["storm_core_sound_slots"] call autotest_presets_fnc_slots, ["sound", _sounds] call autotest_presets_fnc_expectedSlots] call autotest_fnc_checkEqual;
    private _soundIntensity = (values (missionNamespace getVariable ["storm_core_sound_slots", createHashMap])) apply { _x get "intensity" };
    private _soundWrong = _soundIntensity select { abs (_x - _soundCoef * _intensity) > 0.01 };
    ["sounds have their own intensity", _soundWrong, []] call autotest_fnc_checkEqual;

    private _looks = ["post_colorcorrections_0", "post_filmgrain_0", "post_dynamicblur_0"] apply { (_slots getOrDefault [_x, ["", ""]]) select 1 };
    ["post-processing", _looks, _post apply { ["storm_presets_" + _x, ""] select (_x isEqualTo "") }] call autotest_fnc_checkEqual;
    private _postWrong = (["post"] call autotest_presets_fnc_targets) select { abs ((_x select 1) - _postCoef * _intensity) > 0.01 };
    ["post-processing has its own intensity", _postWrong, []] call autotest_fnc_checkEqual;
    private _handles = values (missionNamespace getVariable ["storm_core_post_handles", createHashMap]) apply { _x select 1 };
    // a commit runs in the time of the mission: with a low frame rate right after the start it takes longer
    private _arrived = [{ _this findIf { !ppEffectCommitted _x } isEqualTo -1 }, 15, _handles] call autotest_fnc_waitFor;
    ["post-processing has arrived", _arrived, format ["open %1 of %2, time %3, mission time %4, %5 FPS", _handles select { !ppEffectCommitted _x }, _handles, time, CBA_missionTime, diag_fps]] call autotest_fnc_check;

    {
        _x params ["_effect", "_presets"];
        private _targets = [_effect] call autotest_presets_fnc_targets;
        // the plumes are the second effect of their addon
        private _addon = [_effect, "blowing"] select (_effect isEqualTo "plumes");
        private _names = _presets apply { format ["storm_fx_%1_%2", _addon, _x select 0] };
        [_effect + ": presets", _targets apply { _x select 0 }, _names] call autotest_fnc_checkEqual;
        private _wrong = [];
        { if ( abs ((_x select 1) - ((_presets param [_forEachIndex, ["", 0]]) select 1) * _intensity) > 0.01 ) then { _wrong pushBack _x } } forEach _targets;
        [_effect + ": own intensity", _wrong, []] call autotest_fnc_checkEqual;
        if ( _effect isEqualTo "interference" ) then { continue };
        private _active = count (if ( _addon isEqualTo "blowing" ) then { [_effect] call storm_fx_blowing_fnc_getSlots } else { missionNamespace getVariable [format ["storm_fx_%1_slots", _effect], createHashMap] });
        [_effect + ": active", _active, count _presets] call autotest_fnc_checkEqual;
    } forEach [["blink", _blink], ["lightning", _lightning], ["interference", _interference], ["debris", _debris], ["fires", _fires], ["blowing", _blowing], ["plumes", _plumes]];
    ["compass is disturbed", !isNil "storm_fx_interference_compass", _interference isNotEqualTo []] call autotest_fnc_checkEqual;

    // spotDistance has the factor 0.1
    private _skill = 0.8 * (1 - 0.9 * _skillCoef * _intensity);
    private _skillReached = [{ abs (((_this select 0) skill "spotDistance") - (_this select 1)) < 0.011 }, 5, [_unit, _skill]] call autotest_fnc_waitFor;
    ["skill of the AI", _skillReached, format ["%1, expected %2", _unit skill "spotDistance", _skill]] call autotest_fnc_check;
};


private _tests = [
    ["All storms are there and complete", {
        // the suites before this one leave their own storms in the cache
        storm_core_classCache = nil;

        private _names = autotest_presets_expected apply { _x select 0 };
        private _hasParticles = autotest_presets_expected apply { (_x select 6) isNotEqualTo [] };
        private _storms = "getNumber (_x >> 'scope') == 2 && { 'storm_presets' in configSourceAddonList _x }" configClasses (configFile >> "CfgStorms") apply { configName _x };
        ["storms of the mod", count _storms, 21] call autotest_fnc_checkEqual;

        // every storm and every modifier with its name and description for the lists
        private _inMod = createHashMap;
        private _list = createHashMapFromArray (["CfgStorms"] call storm_core_fnc_listPresets);
        {
            private _storm = _x;
            _inMod set [_storm, [_list getOrDefault [_storm, ""], (["CfgStorms", _storm] call storm_core_fnc_loadClass) getOrDefault ["description", ""]]];
            {
                _x params ["_modifier", "_displayName", "_description"];
                // without those that the mission adds
                if ( isClass (configFile >> "CfgStorms" >> _storm >> "modifiers" >> _modifier) ) then { _inMod set [_storm + " + " + _modifier, [_displayName, _description]] };
            } forEach ([_storm] call storm_core_fnc_listModifiers);
        } forEach _storms;
        ["all storms and modifiers of the mod have a test", keys _inMod - _names, []] call autotest_fnc_checkEqual;
        {
            (_inMod getOrDefault [_x, ["", ""]]) params ["_displayName", "_description"];
            // the lists show the class name when there is no name, and some storms are called like their class. So the config is read too
            ([_x] call autotest_presets_fnc_split) params ["_storm", "_modifiers"];
            private _config = configFile >> "CfgStorms" >> _storm;
            { _config = _config >> "modifiers" >> _x } forEach _modifiers;
            // without an inherited one
            private _hasOwn = configProperties [_config, "configName _x == 'displayName'", false] isNotEqualTo [];
            private _text = getText (_config >> "displayName");
            [_x + ": has a name of its own for the lists", _hasOwn && { _text isNotEqualTo "" } && { _displayName isEqualTo _text } && { !("str_" in toLowerANSI _text) }, format ["own %1, config '%2', list '%3'", _hasOwn, _text, _displayName]] call autotest_fnc_check;
            [_x + ": says what it is like", _description isNotEqualTo "" && { _description isNotEqualTo _displayName } && { !("str_" in toLowerANSI _description) }, _description] call autotest_fnc_check;

            // core writes a warning to the log for everything that it skips
            ([_x] call autotest_presets_fnc_count) params ["_listed", "_usable"];
            [_x + ": no preset is skipped", _usable, _listed] call autotest_fnc_checkEqual;

            private _particles = [_x] call autotest_presets_fnc_particles;
            [_x + ": within the particle limit", (_particles > 0) isEqualTo (_hasParticles select _forEachIndex) && { _particles <= PARTICLE_LIMIT }, _particles] call autotest_fnc_check;
        } forEach _names;

        private _displayNames = _storms apply { _list getOrDefault [_x, ""] };
        ["all names of storms are different", count (_displayNames arrayIntersect _displayNames), count _storms] call autotest_fnc_checkEqual;
        ["the base classes can't be used", ["StormBase", "SnowBase", "SnowBase_Bleak"] select { _x in _list }, []] call autotest_fnc_checkEqual;
    }],

    ["Warnings about clouds", {
        {
            _x params ["_name", "", "", "_rain"];
            if ( _rain isEqualTo "" ) then { _rain = 0 };
            ([_name] call autotest_presets_fnc_split) params ["_storm", "_modifiers"];
            private _warnings = [_storm, 600, 1, 0, _modifiers] call storm_core_fnc_getWarnings;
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

        ([_expected select 0] call autotest_presets_fnc_split) params ['_storm', '_modifiers'];
        [_storm, 6, 1, _modifiers] call storm_core_fnc_request;
        uiSleep 7;
        [_expected, 1, _before, _unit] call autotest_presets_fnc_checkValues;

        [6] call storm_core_fnc_stop;
        uiSleep 5;
        [_before, _unit, (_expected select 1) isNotEqualTo '', (_expected select 4) isNotEqualTo ''] call autotest_presets_fnc_checkClean;
        deleteVehicle _unit;
    ", _forEachIndex], 180];
} forEach autotest_presets_expected;

_tests append [
    ["Sandstorm to snowstorm and back", {
        private _sand = autotest_presets_expected select 0;
        private _snow = autotest_presets_expected select (autotest_presets_expected findIf { (_x select 0) isEqualTo "Snowstorm" });
        private _before = call autotest_presets_fnc_remember;
        private _unit = call autotest_presets_fnc_createUnit;

        ["Sandstorm", 4, 0.8] call storm_core_fnc_request;
        uiSleep 6;
        private _handles = values storm_core_post_handles apply { _x select 1 };
        private _helpers = values storm_core_sound_slots apply { _x get "helper" };

        ["Snowstorm", 9, 0.6] call storm_core_fnc_request;
        uiSleep 4.5;
        ["halfway: particles of both storms", ["storm_core_particle_sources"] call autotest_presets_fnc_slots, ["particle", ["Dust_35", "Dust_High", "SandGrains", "Snow", "SnowHaze", "SnowHaze_High"]] call autotest_presets_fnc_expectedSlots] call autotest_fnc_checkEqual;
        uiSleep 6;
        [_snow, 0.6, _before, _unit] call autotest_presets_fnc_checkValues;
        ["the effects on the screen go on", values storm_core_post_handles apply { _x select 1 }, _handles] call autotest_fnc_checkEqual;
        ["the sounds go on", values storm_core_sound_slots apply { _x get "helper" }, _helpers] call autotest_fnc_checkEqual;

        ["Sandstorm", 9, 1] call storm_core_fnc_request;
        uiSleep 10.5;
        ["rain parameters of the mission are back", rainParams, _before get "rainParams"] call autotest_fnc_checkEqual;
        [_sand, 1, _before, _unit] call autotest_presets_fnc_checkValues;

        [6] call storm_core_fnc_stop;
        uiSleep 5;
        [_before, _unit] call autotest_presets_fnc_checkClean;
        deleteVehicle _unit;
    }, 300],

    ["Example for mission makers", {
        {
            _x params ["_storm", "_count"];
            [_storm + ": all presets can be used", [_storm] call autotest_presets_fnc_count, [_count, _count]] call autotest_fnc_checkEqual;
        // with the birds, which every storm drives away
        } forEach [ ["myMission_WhiteOut", 14], ["myMission_DustOnly", 4], ["Sandstorm + myMission_Night", 17] ];

        private _post = ["CfgStorm_EffectPresets", "myMission_post_Dark"] call storm_core_fnc_getPreset;
        ["own colours: changed value", _post get "brightness", 0.6] call autotest_fnc_checkEqual;
        ["own colours: complete", [_post] call storm_core_post_fnc_isComplete] call autotest_fnc_check;

        private _slots = ["myMission_WhiteOut"] call storm_core_fnc_getStormSlots;
        private _fog = ["CfgStorm_EffectPresets", (_slots get "fog") select 1] call storm_core_fnc_getPreset;
        ["changed view distance",                   _fog get "viewdistance",                         8                                            ] call autotest_fnc_checkEqual;
        ["own colours are used",                    (_slots get "post_colorcorrections_0") select 1, "myMission_post_Dark"                        ] call autotest_fnc_checkEqual;
        ["changed coef, inherited list",            _slots get "ai_skill",                           ["ai_skill", "storm_fx_skill_reducedVisibility", 0.5]] call autotest_fnc_checkEqual;
        ["the rest is as in the storm of the mod",  (_slots get "weather") select 1,                 "storm_fx_weather_SnowStorm"                 ] call autotest_fnc_checkEqual;
        _slots = ["Sandstorm", ["LessFog", "myMission_Night"]] call storm_core_fnc_getStormSlots;
        ["own modifier of the sandstorm",           (_slots get "post_colorcorrections_0") select 1, "myMission_post_Dark"                        ] call autotest_fnc_checkEqual;

        private _before = call autotest_presets_fnc_remember;
        private _unit = call autotest_presets_fnc_createUnit;
        ["myMission_WhiteOut", 4, 1] call storm_core_fnc_request;
        uiSleep 5;
        ["fog of the storm of the mission", [{ abs (([storm_fx_fog_transition get "altitude"] call storm_core_fnc_getVisibility) - 8) < 0.4 }, 15] call autotest_fnc_waitFor, fogParams] call autotest_fnc_check;

        ["myMission_DustOnly", 4, 1] call storm_core_fnc_request;
        uiSleep 6;
        ["only what is in the list", keys (storm_core_state get "slots") select { !((_x select [0, 8]) in ["particle", "sound_st", "avifauna"]) && { ((storm_core_state get "slots") get _x) select 3 > 0 } }, []] call autotest_fnc_checkEqual;

        [4] call storm_core_fnc_stop;
        uiSleep 4;
        [_before, _unit] call autotest_presets_fnc_checkClean;
        deleteVehicle _unit;

        // what the first storm changed goes back to the baseline when the second one doesn't use it. Nothing for later suites
        storm_fx_weather_baseline = nil;
        storm_fx_weather_lastEnd = nil;
        storm_fx_wind_baseline = nil;
        storm_fx_wind_lastEnd = nil;
    }, 90]
];

_tests
