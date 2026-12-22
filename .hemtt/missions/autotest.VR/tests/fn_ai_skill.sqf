/*
* Author: Zorn
* The effect "ai_skill" through the whole chain: request, loop of core, skills of the units and cleanup.
* The civilians of the mission are AI as well and have to get their skills back like the units of the tests.
* Units of other machines and changes of the owner are tested in the multiplayer mission (fn_scenarioSkill.sqf).
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["ai_skill"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

#define SKILLS ["general", "courage", "aimingAccuracy", "aimingShake", "aimingSpeed", "commanding", "spotDistance", "spotTime", "reloadSpeed"]
// factors at intensity 1 in the same order, written down here on purpose and not read from the mod
#define LOW   [0.4, 0.3, 0.15, 0.5, 0.4, 0.4, 0.1, 0.1, 0.5]
#define OTHER [1, 1, 0.5, 1, 1, 1, 0.5, 1, 0]
// a difference below 0.01 is not set
#define TOLERANCE 0.011

autotest_helper_fnc_readSkills = {
    params ["_unit"];
    SKILLS apply { _unit skill _x }
};

// creates units with the given skills, all in one group
autotest_helper_fnc_skillUnits = {
    params ["_list"];
    private _group = createGroup [west, true];
    _list apply {
        private _skills = _x;
        private _unit = _group createUnit ["B_Soldier_F", [100, 100, 0], [], 50, "NONE"];
        { _unit setSkill [_x, _skills select _forEachIndex] } forEach SKILLS;
        _unit
    }
};

autotest_helper_fnc_expectedSkills = {
    params ["_original", "_factors", "_intensity"];
    private _result = [];
    { _result pushBack (_x * (1 + ((_factors select _forEachIndex) - 1) * _intensity)) } forEach _original;
    _result
};

autotest_helper_fnc_skillError = {
    params ["_unit", "_expected"];
    private _error = 0;
    { _error = _error max abs (_x - (_expected select _forEachIndex)) } forEach ([_unit] call autotest_helper_fnc_readSkills);
    _error
};

// waits until all units have the skills for an intensity
autotest_helper_fnc_checkSkills = {
    params ["_name", "_units", "_originals", "_factors", "_intensity"];
    private _expected = _originals apply { [_x, _factors, _intensity] call autotest_helper_fnc_expectedSkills };
    private _fnc_worst = {
        params ["_units", "_expected"];
        private _worst = 0;
        { _worst = _worst max ([_x, _expected select _forEachIndex] call autotest_helper_fnc_skillError) } forEach _units;
        _worst
    };
    private _ok = [{ (_this call (_this select 2)) < TOLERANCE }, 4, [_units, _expected, _fnc_worst]] call autotest_fnc_waitFor;
    [_name, _ok, format ["largest difference %1", [_units, _expected] call _fnc_worst]] call autotest_fnc_check;
};

autotest_helper_fnc_skillHandlers = {
    private _handlers = cba_common_perFrameHandlerArray + (missionNamespace getVariable ["cba_common_eachFrameHandlerArray", []]);
    { (_x select 0) isEqualTo storm_sfx_skill_fnc_processQueue } count _handlers
};

// everything is back as it was, and nothing is left
autotest_helper_fnc_checkSkillsClean = {
    params ["_units", "_originals"];
    ["effect has ended", [{ isNil "storm_core_state" && { isNil "storm_sfx_skill_handle" } }, 20] call autotest_fnc_waitFor] call autotest_fnc_check;

    private _wrong = [];
    { if ( ([_x] call autotest_helper_fnc_readSkills) isNotEqualTo (_originals select _forEachIndex) ) then { _wrong pushBack _x } } forEach _units;
    ["original skills, exactly", _wrong, []] call autotest_fnc_checkEqual;

    private _marked = entities [["CAManBase"], [], true, false] select { !isNil { _x getVariable "storm_sfx_skill_original" } };
    ["no variable left on a unit", _marked, []] call autotest_fnc_checkEqual;

    private _variables = allVariables missionNamespace select {
        (_x select [0, 16]) == "storm_sfx_skill_" && { !("_fnc_" in toLowerANSI _x) } && { !isNil { missionNamespace getVariable _x } }
    };
    ["no global variable left", _variables, []] call autotest_fnc_checkEqual;
    ["no handler left", call autotest_helper_fnc_skillHandlers, 0] call autotest_fnc_checkEqual;
};

[
    ["Preset and commands of the game", {
        params ["_ctx"];

        // storms of this suite and a second effect preset
        storm_core_classCache = createHashMap;
        private _other = createHashMapFromArray [
            ["classname", "autotest_skill_Other"], ["scope", 2], ["effect", "ai_skill"],
            // the others are missing on purpose: no change
            ["aimingaccuracy", 0.5], ["spotdistance", 0.5], ["reloadspeed", 0]
        ];
        storm_core_classCache set ["cfgstorm_effectpresets/autotest_skill_other", _other];
        {
            _x params ["_name", "_preset"];
            storm_core_classCache set ["cfgstorm_presets/" + toLowerANSI _name, createHashMapFromArray [
                ["classname", _name], ["scope", 2], ["displayname", ""],
                ["ai_skill", createHashMapFromArray [ ["presets", [_preset]], ["coef", 1] ]]
            ]];
        } forEach [
            ["skill_Low",   "storm_sfx_skill_reducedVisibility"],
            ["skill_Other", "autotest_skill_Other"               ]
        ];

        private _preset = ["CfgStorm_EffectPresets", "storm_sfx_skill_reducedVisibility"] call storm_core_fnc_getPreset;
        ["values of the preset", SKILLS apply { _preset get toLowerANSI _x }, LOW] call autotest_fnc_checkEqual;
        ["exclusive slot", (["storm_sfx_skill_reducedVisibility"] call storm_core_fnc_resolveEffectPreset) param [1, ""], "ai_skill"] call autotest_fnc_checkEqual;
        ["base class can't be used", ["storm_sfx_skill_base"] call storm_core_fnc_resolveEffectPreset, []] call autotest_fnc_checkEqual;
        // names from before the prefix sfx_ still work
        {
            _x params ["_old", "_new"];
            ["old name " + _old, (["CfgStorm_EffectPresets", _old] call storm_core_fnc_getPreset) getOrDefault ["classname", ""], _new] call autotest_fnc_checkEqual;
        } forEach [
            ["storm_fx_ai_skill_reducedVisibility", "storm_sfx_skill_reducedVisibility"],
            ["STORM_FX_BLINK_Sand",                 "storm_sfx_blink_Sand"],
            ["storm_fx_lightning_Lethal",           "storm_sfx_lightning_Lethal"],
            ["storm_fx_interference_Heavy",         "storm_sfx_interference_Heavy"]
        ];
        ["old name of a base class is still rejected", count (["CfgStorm_EffectPresets", "storm_fx_ai_skill_base"] call storm_core_fnc_getPreset), 0] call autotest_fnc_checkEqual;

        // the effect can only restore skills if the game returns what was set
        private _set = [0.9, 0.8, 0.7, 0.6, 0.5, 0.4, 0.3, 0.2, 0.1];
        private _unit = ([[_set]] call autotest_helper_fnc_skillUnits) select 0;
        private _error = [_unit, _set] call autotest_helper_fnc_skillError;
        ["the game returns the skills that were set", _error < 0.0001, [_unit] call autotest_helper_fnc_readSkills] call autotest_fnc_check;
        _unit setSkill ["general", 0.2];
        ["after setting only 'general': " + str ([_unit] call autotest_helper_fnc_readSkills)] call autotest_fnc_log;
        _unit setSkill 0.5;
        ["after setting all: " + str ([_unit] call autotest_helper_fnc_readSkills)] call autotest_fnc_log;
        deleteVehicle _unit;

        private _units = [[
            _set,
            [1, 1, 1, 1, 1, 1, 1, 1, 1],
            [0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2]
        ]] call autotest_helper_fnc_skillUnits;
        _units append (allUnits select { side _x isEqualTo civilian });
        _ctx set ["units", _units];
        _ctx set ["originals", _units apply { [_x] call autotest_helper_fnc_readSkills }];
        _ctx set ["player", [player] call autotest_helper_fnc_readSkills];
    }],

    ["Skills follow the intensity", {
        params ["_ctx"];
        private _units = _ctx get "units";
        private _originals = _ctx get "originals";

        // always from the original skills: the order must not matter
        {
            ["skill_Low", 0, _x] call storm_core_fnc_request;
            [format ["intensity %1", _x], _units, _originals, LOW, _x] call autotest_helper_fnc_checkSkills;
        } forEach [1, 0.5, 1, 0.1, 0.5];

        // several rounds with the same factors
        uiSleep 3;
        ["still the same after some rounds", _units, _originals, LOW, 0.5] call autotest_helper_fnc_checkSkills;

        private _stored = _units apply { _x getVariable ["storm_sfx_skill_original", []] };
        ["original skills stored on the units", _stored, _originals] call autotest_fnc_checkEqual;
        ["player keeps the skills", [player] call autotest_helper_fnc_readSkills, _ctx get "player"] call autotest_fnc_checkEqual;
        ["no variable on the player", isNil { player getVariable "storm_sfx_skill_original" }] call autotest_fnc_check;
        ["one handler", call autotest_helper_fnc_skillHandlers, 1] call autotest_fnc_checkEqual;
    }],

    ["Transition and a request in the middle of it", {
        params ["_ctx"];
        // reacts strongly and starts at 1, so the skill is the factor itself
        private _unit = (_ctx get "units") select 1;

        ["skill_Low", 0, 0] call storm_core_fnc_request;
        [{ isNil "storm_sfx_skill_handle" }, 20] call autotest_fnc_waitFor;
        ["skill_Low", 10, 1] call storm_core_fnc_request;

        private _fnc_compare = {
            params ["_name"];
            private _skill = _unit skill "spotDistance";
            private _expected = 1 - 0.9 * ([storm_core_state, "ai_skill"] call storm_core_fnc_getIntensity);
            // the loop and the round of the units run once per second each
            [_name, abs (_skill - _expected) < 0.25 && { _skill < 0.95 } && { _skill > 0.15 }, [_skill, _expected]] call autotest_fnc_check;
        };
        uiSleep 4;
        ["on the way up"] call _fnc_compare;

        ["skill_Low", 10, 0.2] call storm_core_fnc_request;
        uiSleep 4;
        ["new target in the middle"] call _fnc_compare;
        uiSleep 6;
        ["target reached", _ctx get "units", _ctx get "originals", LOW, 0.2] call autotest_helper_fnc_checkSkills;
    }, 60],

    ["New units and changes by others during the storm", {
        params ["_ctx"];
        private _units = _ctx get "units";
        private _originals = _ctx get "originals";
        ["skill_Low", 0, 1] call storm_core_fnc_request;

        // skills are set right after the creation, like a mission or Zeus does it
        private _new = ([[[0.8, 0.8, 0.8, 0.8, 0.8, 0.8, 0.8, 0.8, 0.8]]] call autotest_helper_fnc_skillUnits) select 0;
        _units pushBack _new;
        _originals pushBack ([_new] call autotest_helper_fnc_readSkills);
        ["new unit", _units, _originals, LOW, 1] call autotest_helper_fnc_checkSkills;

        // in a vehicle
        private _car = createVehicle ["B_MRAP_01_F", [120, 120, 0], [], 10, "NONE"];
        private _driver = ([[[0.6, 0.6, 0.6, 0.6, 0.6, 0.6, 0.6, 0.6, 0.6]]] call autotest_helper_fnc_skillUnits) select 0;
        _driver moveInDriver _car;
        _ctx set ["car", _car];
        _units pushBack _driver;
        _originals pushBack ([_driver] call autotest_helper_fnc_readSkills);
        ["new unit in a vehicle", _units, _originals, LOW, 1] call autotest_helper_fnc_checkSkills;

        // the new value is the original one from now on
        isNil {
            _new setSkill ["aimingAccuracy", 1];
            (_originals select (_units find _new)) set [2, 1];
        };
        ["one skill changed by someone else", _units, _originals, LOW, 1] call autotest_helper_fnc_checkSkills;

        isNil {
            _new setSkill 0.5;
            _originals set [_units find _new, [_new] call autotest_helper_fnc_readSkills];
        };
        ["all skills changed by someone else", _units, _originals, LOW, 1] call autotest_helper_fnc_checkSkills;
    }],

    ["Another preset cross-fades", {
        params ["_ctx"];
        private _unit = (_ctx get "units") select 1;
        ["skill_Other", 8, 1] call storm_core_fnc_request;

        // same intensity all the time: spotDistance from 0.1 to 0.5, reloadSpeed from 0.5 to 0
        private _course = [];
        for "_i" from 1 to 8 do {
            uiSleep 1;
            _course pushBack (_unit skill "spotDistance");
        };
        private _largest = 0;
        { if ( _forEachIndex > 0 ) then { _largest = _largest max abs (_x - (_course select (_forEachIndex - 1))) } } forEach _course;
        ["no jump", (_course select 0) < 0.25 && { _largest < 0.2 }, _course] call autotest_fnc_check;
        ["new preset", _ctx get "units", _ctx get "originals", OTHER, 1] call autotest_helper_fnc_checkSkills;
    }, 60],

    ["A player takes over a unit", {
        params ["_ctx"];
        private _unit = (_ctx get "units") select 1;
        private _original = (_ctx get "originals") select 1;
        private _player = player;

        selectPlayer _unit;
        ["unit of the player is restored", [{ isNil { _this getVariable "storm_sfx_skill_original" } }, 4, _unit] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["with its original skills", [_unit] call autotest_helper_fnc_readSkills, _original] call autotest_fnc_checkEqual;
        ["the old unit is AI now", [{ !isNil { _this getVariable "storm_sfx_skill_original" } }, 4, _player] call autotest_fnc_waitFor] call autotest_fnc_check;

        selectPlayer _player;
        ["back again", [{ isNil { _this getVariable "storm_sfx_skill_original" } }, 4, _player] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["player has the original skills", [_player] call autotest_helper_fnc_readSkills, _ctx get "player"] call autotest_fnc_checkEqual;
        ["all units follow the storm again", _ctx get "units", _ctx get "originals", OTHER, 1] call autotest_helper_fnc_checkSkills;
    }],

    ["Everything is restored", {
        params ["_ctx"];
        private _units = _ctx get "units";
        private _originals = _ctx get "originals";

        // dies during the storm: no variable may stay on the body
        private _dead = ([[[1, 1, 1, 1, 1, 1, 1, 1, 1]]] call autotest_helper_fnc_skillUnits) select 0;
        ["unit got the variable", [{ !isNil { _this getVariable "storm_sfx_skill_original" } }, 4, _dead] call autotest_fnc_waitFor] call autotest_fnc_check;
        _dead setDamage 1;

        // changed in the last moment, before the next round has seen it
        isNil {
            (_units select 2) setSkill ["courage", 0.77];
            _originals set [2, +(_originals select 2)];
            (_originals select 2) set [1, (_units select 2) skill "courage"];
            [0] call storm_core_fnc_stop;
        };
        [_units, _originals] call autotest_helper_fnc_checkSkillsClean;
        deleteVehicle _dead;
    }],

    ["New storm while units are still being restored", {
        params ["_ctx"];
        // enough for several frames
        private _list = [];
        for "_i" from 1 to 150 do { _list pushBack (SKILLS apply { 0.2 + random 0.8 }) };
        private _units = [_list] call autotest_helper_fnc_skillUnits;
        private _originals = _units apply { [_x] call autotest_helper_fnc_readSkills };

        ["skill_Low", 0, 1] call storm_core_fnc_request;
        private _start = diag_tickTime;
        ["150 units", _units, _originals, LOW, 1] call autotest_helper_fnc_checkSkills;
        [format ["first round of 150 units took %1 s at %2 fps", (diag_tickTime - _start) toFixed 2, round diag_fps]] call autotest_fnc_log;

        // per unit that needs no change, the normal case. A frame handles 10 units
        private _cost = (diag_codePerformance [{ [_this] call storm_sfx_skill_fnc_updateUnit }, _units select 0, 1000]) select 0;
        ["costs less than 1 ms per frame", _cost * 10 < 1, format ["%1 ms per unit", _cost]] call autotest_fnc_check;

        // in the frame in which some units are restored and some are not. Every frame, so in an own handler
        autotest_skillUnits = _units;
        autotest_skillSplit = [];
        [0] call storm_core_fnc_stop;
        private _handle = [{
            if ( !isNil "storm_sfx_skill_factors" || { autotest_skillSplit isNotEqualTo [] } ) exitWith {};
            private _left = { !isNil { _x getVariable "storm_sfx_skill_original" } } count autotest_skillUnits;
            if ( _left isEqualTo 150 || { _left isEqualTo 0 } ) exitWith {};
            autotest_skillSplit = [_left];
            ["skill_Low", 0, 0.5] call storm_core_fnc_request;
        }] call CBA_fnc_addPerFrameHandler;
        [{ autotest_skillSplit isNotEqualTo [] }, 5] call autotest_fnc_waitFor;
        [_handle] call CBA_fnc_removePerFrameHandler;

        ["new storm came in the middle", autotest_skillSplit isNotEqualTo [], autotest_skillSplit] call autotest_fnc_check;
        ["new storm", _units, _originals, LOW, 0.5] call autotest_helper_fnc_checkSkills;

        [0] call storm_core_fnc_stop;
        [_units, _originals] call autotest_helper_fnc_checkSkillsClean;
        { deleteVehicle _x } forEach _units;
        autotest_skillUnits = nil;
        autotest_skillSplit = nil;
    }, 90],

    ["Second storm after the end", {
        params ["_ctx"];
        private _units = _ctx get "units";
        private _originals = _ctx get "originals";

        ["skill_Other", 0, 1] call storm_core_fnc_request;
        ["reduced again", _units, _originals, OTHER, 1] call autotest_helper_fnc_checkSkills;
        [2] call storm_core_fnc_stop;
        [_units, _originals] call autotest_helper_fnc_checkSkillsClean;

        { if ( side group _x isEqualTo west ) then { deleteVehicle _x } } forEach _units;
        deleteVehicle (_ctx getOrDefault ["car", objNull]);
    }],

    // a client in multiplayer does this a moment after setSkill. It must not count as a change by someone else
    ["The game rounds the skills", {
        private _units = [[
            [0.9, 0.85, 0.8, 0.75, 0.7, 0.65, 0.6, 0.55, 0.5],
            [0.8, 0.8, 0.8, 0.8, 0.8, 0.8, 0.8, 0.8, 0.8]
        ]] call autotest_helper_fnc_skillUnits;
        private _originals = _units apply { [_x] call autotest_helper_fnc_readSkills };

        private _handle = [{
            params ["_units"];
            {
                private _unit = _x;
                { _unit setSkill [_x, round ((_unit skill _x) * 127) / 127] } forEach SKILLS;
            } forEach _units;
        }, 0.2, _units] call CBA_fnc_addPerFrameHandler;

        ["skill_Low", 8, 1] call storm_core_fnc_request;
        uiSleep 11;
        private _stored = _units apply { _x getVariable ["storm_sfx_skill_original", []] };
        private _worst = 0;
        {
            private _original = _originals select _forEachIndex;
            { _worst = _worst max abs (_x - (_original param [_forEachIndex, -1])) } forEach _x;
        } forEach _stored;
        ["stored skills stay the original ones", _worst < 0.005 && { !([] in _stored) }, _stored] call autotest_fnc_check;

        private _error = 0;
        {
            private _expected = [_originals select _forEachIndex, LOW, 1] call autotest_helper_fnc_expectedSkills;
            _error = _error max ([_x, _expected] call autotest_helper_fnc_skillError);
        } forEach _units;
        // not set below 0.01, plus the rounding twice
        ["skills are reduced only once", _error < 0.02, _error] call autotest_fnc_check;

        [_handle] call CBA_fnc_removePerFrameHandler;
        [0] call storm_core_fnc_stop;
        ["effect has ended", [{ isNil "storm_sfx_skill_handle" }, 20] call autotest_fnc_waitFor] call autotest_fnc_check;
        _error = 0;
        { _error = _error max ([_x, _originals select _forEachIndex] call autotest_helper_fnc_skillError) } forEach _units;
        ["original skills are back", _error < 0.005, _error] call autotest_fnc_check;
        { deleteVehicle _x } forEach _units;
    }, 60]
]
