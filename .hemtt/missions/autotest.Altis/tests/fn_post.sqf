/*
* Author: Zorn
* The effect "post" through the whole chain: request, loop of core, handles, blending and cleanup.
* The game has no command that returns the values on the screen. What it looks like, and that nothing jumps, is measured by
* the mission postshots.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["post"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

#define SLOT_CC "post_colorcorrections_0"
#define SLOT_FG "post_filmgrain_0"
#define SLOT_DB "post_dynamicblur_0"

// slot ID -> handle
autotest_helper_fnc_handles = {
    private _handles = createHashMap;
    { _handles set [_x, _y select 1] } forEach (missionNamespace getVariable ["storm_core_post_handles", createHashMap]);
    _handles
};

// Creating an effect with a type and priority that exist returns the existing handle. New handles always have a higher number
// than all before them, so a marker shows which one it is. This also finds effects that nobody has a handle of any more
autotest_helper_fnc_isFree = {
    params ["_type", "_priority"];
    private _marker = ppEffectCreate [_type, 900001];
    private _handle = ppEffectCreate [_type, _priority];
    private _isNew = _handle > _marker;
    if ( _isNew ) then { ppEffectDestroy _handle };
    ppEffectDestroy _marker;
    _isNew
};

// [type, first priority] of the presets that are free right now
autotest_helper_fnc_freePriorities = {
    [
        ["ColorCorrections", 1530], ["ColorCorrections", 1531],
        ["FilmGrain",        2030], ["FilmGrain",        2031],
        ["DynamicBlur",      430 ], ["DynamicBlur",      431 ]
    ] select { _x call autotest_helper_fnc_isFree }
};

autotest_helper_fnc_checkNoHandles = {
    params ["_ctx"];
    private _variables = allVariables missionNamespace select {
        (_x select [0, 16]) == "storm_core_post_" && { !("_fnc_" in toLowerANSI _x) } && { !isNil { missionNamespace getVariable _x } }
    };
    ["no variables left", _variables, []] call autotest_fnc_checkEqual;
    ["no effect left in the game", call autotest_helper_fnc_freePriorities, _ctx get "free"] call autotest_fnc_checkEqual;
};

// compares two arrays for ppEffectAdjust with a small tolerance
autotest_helper_fnc_checkValues = {
    params ["_name", "_got", "_expected"];
    private _a = flatten _got;
    private _b = flatten _expected;
    private _same = count _a isEqualTo count _b && { count _got isEqualTo count _expected };
    if ( _same ) then { _same = selectMax ((_a vectorDiff _b) apply { abs _x }) < 0.0001 };
    [_name, _same, [_got, _expected]] call autotest_fnc_check;
};

[
    ["Presets", {
        params ["_ctx"];

        private _names = "getText (_x >> 'effect') == 'post' && { getNumber (_x >> 'scope') == 2 }" configClasses (configFile >> "CfgStorm_EffectPresets");
        _names = _names apply { configName _x };
        ["all presets", count _names, 30] call autotest_fnc_checkEqual;

        {
            private _name = _x;
            private _preset = ["CfgStorm_EffectPresets", _name] call storm_core_fnc_getPreset;
            private _type = _preset get "type";
            [_name + ": slot", ([_name] call storm_core_fnc_resolveEffectPreset) param [1, ""], toLowerANSI format ["post_%1_0", _type]] call autotest_fnc_checkEqual;

            private _missing = (_preset get "parameters") select { !(toLowerANSI _x in _preset) };
            [_name + ": all values exist", _missing, []] call autotest_fnc_checkEqual;

            private _minimum = [0, 0.5] select (_type == "ColorCorrections");
            // only half as strong as the others, so it has to be nearly complete early
            if ( _name == "storm_presets_CC_Mars_Storm_50" ) then { _minimum = 0.8 };
            [_name + ": minimum", _preset get "minimum", _minimum] call autotest_fnc_checkEqual;
        } forEach _names;

        _ctx set ["free", call autotest_helper_fnc_freePriorities];
        ["priorities are free without a storm", count (_ctx get "free"), 6] call autotest_fnc_checkEqual;

        // storms of this suite, the effect presets are the real ones
        storm_core_classCache = createHashMap;
        {
            _x params ["_name", "_types"];
            storm_core_classCache set ["cfgstorms/" + toLowerANSI _name, createHashMapFromArray [
                ["classname", _name], ["scope", 2], ["displayname", ""],
                ["postprocessing", createHashMapFromArray (_types apply { [_x select 0, "storm_presets_" + (_x select 1)] })]
            ]];
        } forEach [
            ["post_Sand", [["colorcorrections", "CC_Mars_Storm"], ["filmgrain", "FG_Storm"], ["blur", "DB_20"]]],
            ["post_Snow", [["colorcorrections", "CC_ColdSnow"], ["filmgrain", "FG_Storm_10"]]],
            ["post_Type", [["colorcorrections", "Type"]]],
            ["post_Bad",  [["colorcorrections", "Bad"]]],
            ["post_Incomplete", [["colorcorrections", "Incomplete"]]]
        ];

        // a blur in the slot of the colour corrections, and an effect that the game doesn't know
        {
            _x params ["_name", "_type"];
            private _preset = +(["CfgStorm_EffectPresets", "storm_presets_DB_20"] call storm_core_fnc_getPreset);
            _preset set ["classname", "storm_presets_" + _name];
            _preset set ["slot", SLOT_CC];
            _preset set ["type", _type];
            storm_core_classCache set ["cfgstorm_effectpresets/storm_presets_" + toLowerANSI _name, _preset];
        } forEach [ ["Type", "DynamicBlur"], ["Bad", "autotest_doesNotExist"] ];

        // what a mission gets that doesn't derive its preset from a class of STORM
        storm_core_classCache set ["cfgstorm_effectpresets/storm_presets_incomplete", createHashMapFromArray [
            ["classname", "storm_presets_Incomplete"], ["scope", 2], ["effect", "post"], ["slot", SLOT_CC], ["type", "ColorCorrections"]
        ]];
    }],

    ["Values between neutral and preset", {
        private _fnc = storm_core_post_fnc_getValues;
        private _preset = ["CfgStorm_EffectPresets", "storm_presets_CC_Mars_Storm"] call storm_core_fnc_getPreset;

        // the first three numbers of a colour have no effect while the last one is neutral
        ["colour correction: neutral", [_preset, 0] call _fnc,
            [1, 1, 0, [0.5, -0.1, -0.6, 0], [-0.4, 1, 2.4, 1], [0.33, 0.33, 0.33, 0]]] call autotest_helper_fnc_checkValues;
        ["colour correction: half", [_preset, 0.5] call _fnc,
            [0.9, 0.9, 0.025, [0.5, -0.1, -0.6, 0.1], [-0.4, 1, 2.4, 1.15], [0.33, 0.33, 0.33, 0]]] call autotest_helper_fnc_checkValues;
        ["colour correction: full", [_preset, 1] call _fnc,
            [0.8, 0.8, 0.05, [0.5, -0.1, -0.6, 0.2], [-0.4, 1, 2.4, 1.3], [0.33, 0.33, 0.33, 0]]] call autotest_helper_fnc_checkValues;

        _preset = ["CfgStorm_EffectPresets", "storm_presets_FG_Storm"] call storm_core_fnc_getPreset;
        ["film grain: neutral", [_preset, 0]   call _fnc, [0, 0.7, 2.4, 0.2, 0.5, 0]]     call autotest_helper_fnc_checkValues;
        ["film grain: half",    [_preset, 0.5] call _fnc, [0.075, 0.7, 2.4, 0.2, 0.5, 0]] call autotest_helper_fnc_checkValues;

        _preset = ["CfgStorm_EffectPresets", "storm_presets_DB_20"] call storm_core_fnc_getPreset;
        ["blur: neutral", [_preset, 0]   call _fnc, [0]]   call autotest_helper_fnc_checkValues;
        ["blur: half",    [_preset, 0.5] call _fnc, [0.1]] call autotest_helper_fnc_checkValues;
    }],

    ["Minimum while the storm holds", {
        private _fnc = storm_core_post_fnc_getStrength;
        private _preset = ["CfgStorm_EffectPresets", "storm_presets_CC_ColdSnow"] call storm_core_fnc_getPreset;
        {
            _x params ["_intensity", "_expected"];
            [format ["colour correction at %1", _intensity], [_preset, _intensity] call _fnc, _expected] call autotest_fnc_checkEqual;
        } forEach [ [0, 0], [0.01, 0.5], [0.5, 0.5], [0.8, 0.8], [1, 1] ];

        _preset = ["CfgStorm_EffectPresets", "storm_presets_FG_Storm"] call storm_core_fnc_getPreset;
        ["film grain has none", [_preset, 0.1] call _fnc, 0.1] call autotest_fnc_checkEqual;
    }],

    ["Strength for a late joiner", {
        private _preset = ["CfgStorm_EffectPresets", "storm_presets_CC_ColdSnow"] call storm_core_fnc_getPreset;
        ["without a storm: the given intensity", [SLOT_CC, _preset, 0.3] call storm_core_post_fnc_getStartStrength, 0.3] call autotest_fnc_checkEqual;

        {
            _x params ["_name", "_from", "_to", "_expected"];
            // 60 % of the transition are over. In one frame, so that the loop never sees this state
            isNil {
                storm_core_state = createHashMapFromArray [
                    ["timeStart", CBA_missionTime - 6],
                    ["timeEnd",   CBA_missionTime + 4],
                    ["slots",     createHashMapFromArray [ [SLOT_CC, ["post", "storm_presets_CC_ColdSnow", _from, _to]] ]]
                ];
                private _intensity = [storm_core_state, SLOT_CC] call storm_core_fnc_getIntensity;
                autotest_strength = [SLOT_CC, _preset, _intensity] call storm_core_post_fnc_getStartStrength;
                storm_core_state = nil;
            };
            [_name, abs (autotest_strength - _expected) < 0.001, [autotest_strength, _expected]] call autotest_fnc_check;
        } forEach [
            ["start of a strong storm",        0,   1,   0.6],
            ["start of a weak storm",          0,   0.2, 0.3],
            ["end of a strong storm",          1,   0,   0.4],
            ["end of a weak storm",            0.2, 0,   0.2],
            ["change between two weak storms", 0.1, 0.3, 0.5],
            ["from weak to strong",            0.2, 1,   0.8]
        ];
        autotest_strength = nil;
    }],

    ["One handle per slot", {
        params ["_ctx"];
        [_ctx] call autotest_helper_fnc_checkNoHandles;

        ["post_Sand", 4, 1] call storm_core_fnc_request;
        uiSleep 1.5;

        private _handles = call autotest_helper_fnc_handles;
        private _slots = keys _handles;
        _slots sort true;
        ["three types, three slots", _slots, [SLOT_CC, SLOT_DB, SLOT_FG]] call autotest_fnc_checkEqual;
        private _values = values _handles;
        ["three different handles", count (_values arrayIntersect _values), 3] call autotest_fnc_checkEqual;
        ["all are enabled", _values select { !ppEffectEnabled _x }, []] call autotest_fnc_checkEqual;
        ["only one effect of each type in the game", call autotest_helper_fnc_freePriorities,
            [["ColorCorrections", 1531], ["FilmGrain", 2031], ["DynamicBlur", 431]]] call autotest_fnc_checkEqual;

        ["blending during the transition", _values select { ppEffectCommitted _x }, []] call autotest_fnc_checkEqual;
        uiSleep 3.5;
        ["done at the end of the transition", _values select { !ppEffectCommitted _x }, []] call autotest_fnc_checkEqual;
        _ctx set ["handles", _handles];
    }],

    ["Another preset in the same slot", {
        params ["_ctx"];
        private _before = _ctx get "handles";
        ["post_Snow", 3, 1] call storm_core_fnc_request;
        uiSleep 1.5;

        private _handles = call autotest_helper_fnc_handles;
        ["the handles stay, the blur fades out", _handles, _before] call autotest_fnc_checkEqual;
        ["they blend to the new look", values _handles select { ppEffectCommitted _x }, []] call autotest_fnc_checkEqual;

        uiSleep 3;
        _handles = call autotest_helper_fnc_handles;
        ["slots of the new storm", [SLOT_CC, SLOT_FG, SLOT_DB] apply { _x in _handles }, [true, true, false]] call autotest_fnc_checkEqual;
        ["same handle for both looks", _handles get SLOT_CC, _before get SLOT_CC] call autotest_fnc_checkEqual;
        ["blending is done", values _handles select { !ppEffectCommitted _x }, []] call autotest_fnc_checkEqual;
        ["the blur is destroyed", ["DynamicBlur", 430] call autotest_helper_fnc_isFree] call autotest_fnc_check;
    }],

    ["Request during a transition", {
        params ["_ctx"];
        private _before = call autotest_helper_fnc_handles get SLOT_CC;
        ["post_Sand", 20, 1] call storm_core_fnc_request;
        uiSleep 2;
        ["first transition runs", !ppEffectCommitted _before] call autotest_fnc_check;

        ["post_Snow", 3, 0.2] call storm_core_fnc_request;
        uiSleep 1.5;
        ["same handle", call autotest_helper_fnc_handles get SLOT_CC, _before] call autotest_fnc_checkEqual;
        ["second transition runs", !ppEffectCommitted _before] call autotest_fnc_check;
        uiSleep 2.5;
        ["the second one sets the duration", ppEffectCommitted _before] call autotest_fnc_check;

        [2] call storm_core_fnc_stop;
        uiSleep 1.2;
        ["still there while it fades out", ppEffectEnabled _before && { !ppEffectCommitted _before }] call autotest_fnc_check;
        [] call autotest_helper_fnc_checkClean;
        [_ctx] call autotest_helper_fnc_checkNoHandles;
    }],

    ["Duration 0", {
        params ["_ctx"];
        ["post_Sand", 0, 1] call storm_core_fnc_request;
        uiSleep 0.5;
        private _handles = values (call autotest_helper_fnc_handles);
        ["at the target at once", count _handles isEqualTo 3 && { _handles findIf { !ppEffectCommitted _x } isEqualTo -1 }, _handles] call autotest_fnc_check;

        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;
        [_ctx] call autotest_helper_fnc_checkNoHandles;
    }],

    ["Late joiner", {
        params ["_ctx"];
        // a state that was sent 6 s ago, with 4 s left
        isNil {
            [createHashMapFromArray [
                ["revision",  storm_core_revision + 1],
                ["storm",     "post_Snow"],
                ["timeStart", CBA_missionTime - 6],
                ["timeEnd",   CBA_missionTime + 4],
                ["slots",     createHashMapFromArray [ [SLOT_CC, ["post", "storm_presets_CC_ColdSnow", 0, 1]] ]]
            ]] call storm_core_fnc_handleUpdate;
        };
        uiSleep 2;
        private _handle = call autotest_helper_fnc_handles getOrDefault [SLOT_CC, -1];
        ["blends to the target", _handle >= 0 && { !ppEffectCommitted _handle }] call autotest_fnc_check;
        uiSleep 2.5;
        ["over the remaining time only", ppEffectCommitted _handle] call autotest_fnc_check;

        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;
        [_ctx] call autotest_helper_fnc_checkNoHandles;
    }],

    ["Priority is used by another mod", {
        params ["_ctx"];
        private _other = ppEffectCreate ["ColorCorrections", 1530];
        _other ppEffectEnable true;

        ["post_Snow", 0, 1] call storm_core_fnc_request;
        uiSleep 0.5;
        private _handle = call autotest_helper_fnc_handles getOrDefault [SLOT_CC, -1];
        ["gets an effect of its own", _handle >= 0 && { _handle isNotEqualTo _other }, [_handle, _other]] call autotest_fnc_check;
        ["with the next priority", ["ColorCorrections", 1531] call autotest_helper_fnc_isFree, false] call autotest_fnc_checkEqual;

        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;
        ["the other effect is still there", ppEffectEnabled _other] call autotest_fnc_check;
        ppEffectDestroy _other;
        [_ctx] call autotest_helper_fnc_checkNoHandles;

        // the same number, but another type
        _other = ppEffectCreate ["DynamicBlur", 1530];
        _other ppEffectEnable true;
        _handle = ["ColorCorrections", 1530] call storm_core_post_fnc_createHandle;
        ["other type: an effect of its own", _handle >= 0 && { _handle isNotEqualTo _other }, [_handle, _other]] call autotest_fnc_check;
        [format ["other type: the same priority is %1", ["used by STORM", "still free"] select (["ColorCorrections", 1530] call autotest_helper_fnc_isFree)]] call autotest_fnc_log;
        ppEffectDestroy _handle;
        ["other type: still there", ppEffectEnabled _other] call autotest_fnc_check;
        ppEffectDestroy _other;
        [_ctx] call autotest_helper_fnc_checkNoHandles;
    }],

    ["Presets that don't fit", {
        params ["_ctx"];
        ["post_Snow", 0, 1] call storm_core_fnc_request;
        uiSleep 0.5;
        ["post_Type", 0, 1] call storm_core_fnc_request;
        uiSleep 0.5;
        ["another type in the slot: the old effect is destroyed", ["ColorCorrections", 1530] call autotest_helper_fnc_isFree] call autotest_fnc_check;
        ["and the new one created", ["DynamicBlur", 430] call autotest_helper_fnc_isFree, false] call autotest_fnc_checkEqual;

        ["post_Bad", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        ["unknown type: the storm still runs", !isNil "storm_core_state"] call autotest_fnc_check;
        [_ctx] call autotest_helper_fnc_checkNoHandles;

        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;
    }],

    ["Other unit, Zeus and spectator", {
        ["post_Sand", 0, 1] call storm_core_fnc_request;
        uiSleep 0.5;
        private _handles = call autotest_helper_fnc_handles;
        private _fnc_check = {
            params ["_name"];
            [_name + ": same handles", call autotest_helper_fnc_handles, _handles] call autotest_fnc_checkEqual;
            [_name + ": still enabled", values _handles select { !ppEffectEnabled _x }, []] call autotest_fnc_checkEqual;
        };

        // singleplayer has no respawn, but the player gets a new unit the same way
        private _unit = player;
        private _other = createGroup civilian createUnit ["C_man_1", autotest_base vectorAdd [50, 50, 0], [], 0, "NONE"];
        selectPlayer _other;
        uiSleep 1.5;
        ["other unit"] call _fnc_check;
        selectPlayer _unit;
        deleteVehicle _other;

        private _curator = createGroup sideLogic createUnit ["ModuleCurator_F", [0, 0, 0], [], 0, "NONE"];
        player assignCurator _curator;
        [{ !isNull getAssignedCuratorLogic player }, 5] call autotest_fnc_waitFor;
        openCuratorInterface;
        if ( [{ !isNull curatorCamera }, 5] call autotest_fnc_waitFor ) then {
            uiSleep 1.5;
            ["Zeus"] call _fnc_check;
            findDisplay 312 closeDisplay 2;
            [{ isNull curatorCamera }, 5] call autotest_fnc_waitFor;
            uiSleep 1.5;
            ["after Zeus"] call _fnc_check;
        } else {
            ["the Zeus interface didn't open"] call autotest_fnc_log;
        };
        deleteVehicle _curator;

        ["Initialize", [player, [], true]] call BIS_fnc_EGSpectator;
        uiSleep 1.5;
        ["spectator"] call _fnc_check;
        ["Terminate"] call BIS_fnc_EGSpectator;
        uiSleep 1;
        ["after the spectator"] call _fnc_check;

        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;
    }],

    ["Accelerated time", {
        params ["_ctx"];
        // not a check: it shows if the clock of the game's blending is the one of the storm
        setAccTime 4;
        ["post_Snow", 12, 1] call storm_core_fnc_request;
        private _start = diag_tickTime;
        waitUntil { SLOT_CC in (call autotest_helper_fnc_handles) || { diag_tickTime > _start + 5 } };
        private _handle = call autotest_helper_fnc_handles getOrDefault [SLOT_CC, -1];
        waitUntil { ppEffectCommitted _handle || { diag_tickTime > _start + 15 } };
        [format ["12 s at 4x speed: blending took %1 s", diag_tickTime - _start]] call autotest_fnc_log;
        setAccTime 1;

        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;
        [_ctx] call autotest_helper_fnc_checkNoHandles;

    }],

    ["Incomplete presets", {
        params ["_ctx"];
        private _fnc = storm_core_post_fnc_isComplete;

        private _names = "getText (_x >> 'effect') == 'post' && { getNumber (_x >> 'scope') == 2 }" configClasses (configFile >> "CfgStorm_EffectPresets");
        _names = _names apply { configName _x };
        ["all presets of STORM are complete", _names select { !([["CfgStorm_EffectPresets", _x] call storm_core_fnc_getPreset] call _fnc) }, []] call autotest_fnc_checkEqual;

        private _complete = ["CfgStorm_EffectPresets", "storm_presets_CC_Alias"] call storm_core_fnc_getPreset;
        {
            private _preset = +_complete;
            _preset deleteAt _x;
            ["without " + _x, [_preset] call _fnc, false] call autotest_fnc_checkEqual;
        } forEach ["type", "priority", "minimum", "parameters", "neutral", "contrast", "blending_rgba"];
        {
            _x params ["_name", "_key", "_value"];
            private _preset = +_complete;
            _preset set [_key, _value];
            [_name, [_preset] call _fnc, false] call autotest_fnc_checkEqual;
        } forEach [
            ["priority as text",           "priority",      "1500"   ],
            ["number instead of a colour", "blending_rgba", 1        ],
            ["colour with three values",   "blending_rgba", [1, 1, 1]],
            ["text in a colour",           "blending_rgba", [1, 1, 1, "1"]]
        ];

        ["post_Incomplete", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        ["the storm still runs", !isNil "storm_core_state"] call autotest_fnc_check;
        [_ctx] call autotest_helper_fnc_checkNoHandles;

        // the slot is in use: the old look must not stay on the screen
        ["post_Snow", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        ["a complete preset works again", SLOT_CC in (call autotest_helper_fnc_handles)] call autotest_fnc_check;
        ["post_Incomplete", 4, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        ["the old effect in the slot is removed", SLOT_CC in (call autotest_helper_fnc_handles), false] call autotest_fnc_checkEqual;
        ["the other slots fade out as usual", SLOT_FG in (call autotest_helper_fnc_handles)] call autotest_fnc_check;

        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;
        [_ctx] call autotest_helper_fnc_checkNoHandles;

        // later suites load everything from config again
        storm_core_classCache = nil;
    }],

    ["Exposure", {
        ["the game chooses alone", apertureParams select 1, false] call autotest_fnc_checkEqual;
        // how many times darker than the game would make it
        private _fnc_factor = { (apertureParams select 0) / ((apertureParams select 2) max 0.01) };
        private _estimated = apertureParams select 2;
        // a bright day gets the full effect, see NIGHT and DAY in fn_tickExposure.sqf
        private _light = linearConversion [ln 5, ln 20, ln (_estimated max 0.01), 0, 1, true];
        {
            _x params ["_intensity", "_most"];
            ["autotest_exposure", "storm_presets_Exposure_Dark", _intensity] call storm_core_post_fnc_applyExposure;
            private _expected = 1 + (_most - 1) * _light;
            [format ["intensity %1, aperture of the game %2", _intensity, _estimated]] call autotest_fnc_log;
            uiSleep 5;
            private _got = call _fnc_factor;
            [format ["intensity %1: %2 times darker", _intensity, _expected], abs (_got - _expected) < 0.15 * _expected, _got] call autotest_fnc_check;
        } forEach [ [1, 4], [0.5, 2.5] ];

        ["autotest_exposure"] call storm_core_post_fnc_removeExposure;
        ["the game chooses alone again", [{ !(apertureParams select 1) }, 2] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["no variables left", [isNil "storm_core_post_exposures", isNil "storm_core_post_exposure"], [true, true]] call autotest_fnc_checkEqual;
    }, 30],

    ["Numbers of handles in the game", {
        // storm_core_post_fnc_createHandle relies on this
        isNil {
            private _first = ppEffectCreate ["ColorCorrections", 900002];
            private _again = ppEffectCreate ["ColorCorrections", 900002];
            ["same type and priority: the existing handle", _again, _first] call autotest_fnc_checkEqual;
            ppEffectDestroy _first;

            private _second = ppEffectCreate ["ColorCorrections", 900002];
            private _third = ppEffectCreate ["FilmGrain", 900003];
            ["a number isn't used again, and they go up", _first < _second && { _second < _third }, [_first, _second, _third]] call autotest_fnc_check;
            ppEffectDestroy [_second, _third];
        };
    }]
]
