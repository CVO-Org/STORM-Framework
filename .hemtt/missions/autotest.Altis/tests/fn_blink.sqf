/*
* Author: Zorn
* The effect "blink" through the whole chain: who blinks, how often, and that the picture always gets clear again.
* What it looks like is nothing a test can tell.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["blink"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

// timers in the list of CBA. Newer versions have a list of their own for handlers that run every frame
autotest_helper_fnc_blinkHandlers = {
    params ["_function"];
    private _handlers = cba_common_perFrameHandlerArray + (missionNamespace getVariable ["cba_common_eachFrameHandlerArray", []]);
    { (_x select 0) isEqualTo _function } count _handlers
};

autotest_helper_fnc_blinks = { !isNil "storm_sfx_blink_blink" };
autotest_helper_fnc_blinkDisplay = { uiNamespace getVariable ["storm_sfx_blink_display", displayNull] };

// nothing on the screen, and nothing that runs every frame
autotest_helper_fnc_checkClear = {
    params ["_name"];
    [_name + ": no blink", call autotest_helper_fnc_blinks, false] call autotest_fnc_checkEqual;
    [_name + ": the dark layer is gone", isNull (call autotest_helper_fnc_blinkDisplay)] call autotest_fnc_check;
    [_name + ": no handler for every frame", [storm_sfx_blink_fnc_blinkFrame] call autotest_helper_fnc_blinkHandlers, 0] call autotest_fnc_checkEqual;
    if ( !isNil "storm_sfx_blink_blurHandle" ) then {
        [_name + ": the blur is off", ppEffectEnabled storm_sfx_blink_blurHandle, false] call autotest_fnc_checkEqual;
    };
};

autotest_helper_fnc_checkNoBlinking = {
    ["after the storm"] call autotest_helper_fnc_checkClear;
    ["no timer left", [storm_sfx_blink_fnc_tick] call autotest_helper_fnc_blinkHandlers, 0] call autotest_fnc_checkEqual;
    private _variables = allVariables missionNamespace select {
        (_x select [0, 16]) == "storm_sfx_blink_" && { !("_fnc_" in toLowerANSI _x) } && { !isNil { missionNamespace getVariable _x } }
    };
    ["only the setting is left", _variables apply { toLowerANSI _x }, ["storm_sfx_blink_set_strength"]] call autotest_fnc_checkEqual;
};

// writes everything above the eyes of the player to the log, to see what isOutside takes for a roof
autotest_helper_fnc_logRoof = {
    params ["_name"];
    isNil {
        private _eyes = eyePos player;
        private _up = vectorUp vehicle player;
        [format ["%1: insideBuilding %2, eyes %3 m above the ground, up %4", _name, insideBuilding player, (ASLToAGL _eyes) select 2, _up]] call autotest_fnc_log;
        {
            private _lod = _x;
            private _hits = lineIntersectsSurfaces [_eyes, _eyes vectorAdd (_up vectorMultiply 20), player, objNull, true, -1, _lod, "NONE", false];
            [format ["%1: %2 has %3 hits", _name, _lod, count _hits]] call autotest_fnc_log;
            {
                _x params ["_position", "", "_object", "_parent", ["_selections", []], ["_surface", ""]];
                [format ["    %1 m above the eyes: object %2 (%3, the player: %4), parent %5 (%6), position %7, selections %8, surface %9",
                    (_position vectorDiff _eyes) vectorDotProduct _up,
                    _object, typeOf _object, _object isEqualTo player, _parent, typeOf _parent, _position, _selections, _surface
                ]] call autotest_fnc_log;
            } forEach _hits;
        } forEach ["FIRE", "GEOM"];
    };
};

// counts the blinks that start within some seconds
autotest_helper_fnc_countBlinks = {
    params ["_seconds"];
    private _starts = [];
    private _end = diag_tickTime + _seconds;
    while { diag_tickTime < _end } do {
        isNil { if ( call autotest_helper_fnc_blinks ) then { _starts pushBackUnique (storm_sfx_blink_blink get "start") } };
        uiSleep 0.02;
    };
    _starts
};

[
    ["Presets", {
        params ["_ctx"];

        _ctx set ["loadout", getUnitLoadout player];
        removeGoggles player;
        removeHeadgear player;
        player setPosATL autotest_base;

        // storms of this suite. The effect presets Often, Quiet and Bare exist only here
        storm_core_classCache = createHashMap;
        {
            storm_core_classCache set ["cfgstorm_presets/blink_" + toLowerANSI _x, createHashMapFromArray [
                ["classname", "blink_" + _x], ["scope", 2], ["displayname", ""],
                ["blink", createHashMapFromArray [ ["presets", ["storm_sfx_blink_" + _x]], ["coef", 1] ]]
            ]];
        } forEach ["Sand", "Snow", "Often", "Quiet", "Bare"];

        {
            _x params ["_name", "_values"];
            storm_core_classCache set ["cfgstorm_effectpresets/storm_sfx_blink_" + toLowerANSI _name, createHashMapFromArray ([
                ["classname", "storm_sfx_blink_" + _name], ["scope", 2], ["effect", "blink"]
            ] + _values)];
        } forEach [
            // asks for more than the limits allow
            ["Often", [ ["pausemin", 0], ["pausemax", 0], ["duration", 0.5] ]],
            // no blink of its own during a test
            ["Quiet", [ ["pausemin", 10000], ["pausemax", 10000] ]],
            // like a class in a mission that doesn't inherit from the base class
            ["Bare",  []]
        ];

        private _names = "getText (_x >> 'effect') == 'blink' && { getNumber (_x >> 'scope') == 2 }" configClasses (configFile >> "CfgStorm_EffectPresets");
        _names = _names apply { configName _x };
        _names sort true;
        ["all presets", _names, ["storm_sfx_blink_Sand", "storm_sfx_blink_Snow"]] call autotest_fnc_checkEqual;

        {
            private _preset = ["CfgStorm_EffectPresets", _x] call storm_core_fnc_getPreset;
            [_x + ": exclusive slot", ([_x] call storm_core_fnc_resolveEffectPreset) param [1, ""], "blink"] call autotest_fnc_checkEqual;

            private _missing = ["pausemin", "pausemax", "duration", "darkness", "blur"] select { !((_preset getOrDefault [_x, ""]) isEqualType 0) };
            [_x + ": all values are numbers", _missing, []] call autotest_fnc_checkEqual;
            [_x + ": the limits don't change its pauses", (_preset get "pausemin") * 0.6 >= 3] call autotest_fnc_check;
        } forEach _names;

        private _sand = ["CfgStorm_EffectPresets", "storm_sfx_blink_Sand"] call storm_core_fnc_getPreset;
        private _snow = ["CfgStorm_EffectPresets", "storm_sfx_blink_Snow"] call storm_core_fnc_getPreset;
        ["sand is stronger than snow",
            (_sand get "pausemin") < (_snow get "pausemin") && { (_sand get "pausemax") < (_snow get "pausemax") } && { (_sand get "darkness") > (_snow get "darkness") }
        ] call autotest_fnc_check;
    }],

    ["Pause follows the intensity", {
        private _preset = createHashMapFromArray [ ["pausemin", 10], ["pausemax", 50] ];
        {
            _x params ["_intensity", "_variation", "_expected"];
            private _got = [_preset, _intensity, _variation] call storm_sfx_blink_fnc_getPause;
            [format ["intensity %1, factor %2", _intensity, _variation], abs (_got - _expected) < 0.001, _got] call autotest_fnc_check;
        } forEach [
            [0,   1,   50],
            [0.5, 1,   30],
            [1,   1,   10],
            [1,   1.4, 14],
            [1,   0.6, 6 ],
            // the shortest pause
            [1,   0.1, 3 ]
        ];

        private _none = createHashMapFromArray [ ["pausemin", -5], ["pausemax", 0] ];
        ["no preset gets below 3 seconds", [0, 0.5, 1, 2] apply { [_none, _x, 0.6] call storm_sfx_blink_fnc_getPause }, [3, 3, 3, 3]] call autotest_fnc_checkEqual;

        private _closure = [0, 0.15, 0.3, 0.45, 0.725, 1, 2] apply { round (([_x] call storm_sfx_blink_fnc_getClosure) * 100) };
        ["a blink begins and ends with open eyes", _closure, [0, 50, 100, 100, 50, 0, 0]] call autotest_fnc_checkEqual;
    }],

    ["What protects the eyes", {
        private _item = { [_this] call storm_core_fnc_isEyeProtection };
        private _ace = isNumber (configFile >> "CfgGlasses" >> "None" >> "ACE_Protection");
        ["ACE goggles are loaded", _ace] call autotest_fnc_check;

        {
            _x params ["_class", "_expected"];
            if ( isClass (configFile >> "CfgGlasses" >> _class) || { isClass (configFile >> "CfgWeapons" >> _class) } ) then {
                [_class, _class call _item, _expected] call autotest_fnc_checkEqual;
            } else {
                // Contact for example is a mod of its own
                [_class + " isn't loaded"] call autotest_fnc_log;
            };
        } forEach [
            ["G_Combat",                     true ],
            ["G_Lowprofile",                 true ],
            ["G_Balaclava_combat",           true ],
            ["G_AirPurifyingRespirator_01_F", true],
            ["G_RegulatorMask_F",            true ],
            ["G_Goggles_VR",                 true ],
            ["G_Spectacles",                 false],
            ["G_Shades_Black",               false],
            ["G_Balaclava_blk",              false],
            ["G_Respirator_white_F",         false],

            ["H_PilotHelmetFighter_B",       true ],
            ["H_PilotHelmetHeli_O",          true ],
            ["H_CrewHelmetHeli_I",           true ],
            ["H_RacingHelmet_2_F",           true ],
            ["H_HelmetB_TI_tna_F",           true ],
            ["H_HelmetO_ViperSP_hex_F",      true ],
            ["H_HelmetB",                    false],
            ["H_HelmetCrew_B",               false],
            ["H_Cap_red",                    false],
            ["H_HelmetHBK_chops_F",          false],

            ["NVGoggles",                    false],
            ["",                             false],
            ["autotest_doesNotExist",        false]
        ];

        // the unit, not only the item
        ["bare face", [player] call storm_core_fnc_hasEyeProtection, false] call autotest_fnc_checkEqual;
        player addGoggles "G_Combat";
        ["goggles", [player] call storm_core_fnc_hasEyeProtection, true] call autotest_fnc_checkEqual;
        removeGoggles player;
        player addHeadgear "H_RacingHelmet_1_F";
        ["closed helmet", [player] call storm_core_fnc_hasEyeProtection, true] call autotest_fnc_checkEqual;
        player addHeadgear "H_HelmetB";
        player linkItem "NVGoggles";
        ["open helmet and night vision", [player] call storm_core_fnc_hasEyeProtection, false] call autotest_fnc_checkEqual;

        // own items, with upper case, quotes and spaces
        private _before = storm_core_set_eyeProtection;
        ["storm_core_set_eyeProtection", "autotest_x, ""h_helmetb"",G_SPECTACLES", 2, "server"] call CBA_settings_fnc_set;
        if ( "autotest_x" in storm_core_set_eyeProtection ) then {
            ["list: headgear", [player] call storm_core_fnc_hasEyeProtection, true] call autotest_fnc_checkEqual;
            ["list: glasses", "G_Spectacles" call _item, true] call autotest_fnc_checkEqual;
            ["list: only whole names", "H_Helmet" call _item, false] call autotest_fnc_checkEqual;

            ["storm_core_set_eyeProtection", "NVGoggles", 2, "server"] call CBA_settings_fnc_set;
            ["list: night vision", [player] call storm_core_fnc_hasEyeProtection, true] call autotest_fnc_checkEqual;
        } else {
            ["the list can be changed", false, storm_core_set_eyeProtection] call autotest_fnc_check;
        };
        ["storm_core_set_eyeProtection", _before, 0, "server"] call CBA_settings_fnc_set;

        player unlinkItem "NVGoggles";
        removeHeadgear player;
    }],

    ["Inside and outside", {
        private _check = {
            params ["_name", "_expected"];
            [_name, [player] call storm_core_fnc_isOutside, _expected] call autotest_fnc_checkEqual;
        };

        ["in the open", true] call _check;
        ["exposed without protection", [player] call storm_core_fnc_isExposed, true] call autotest_fnc_checkEqual;
        player addGoggles "G_Combat";
        ["not exposed with goggles", [player] call storm_core_fnc_isExposed, false] call autotest_fnc_checkEqual;
        removeGoggles player;

        private _house = createVehicle ["Land_i_House_Small_01_V1_F", autotest_base vectorAdd [50, 50, 0], [], 0, "CAN_COLLIDE"];
        player setPosATL (_house buildingPos 0);
        uiSleep 2;
        [format ["insideBuilding in the house: %1", insideBuilding player]] call autotest_fnc_log;
        ["in a house", false] call _check;
        player setPosATL autotest_base;
        uiSleep 1;
        ["left the house", true] call _check;
        deleteVehicle _house;

        {
            _x params ["_name", "_class", "_getIn", "_expected"];
            private _vehicle = createVehicle [_class, autotest_base vectorAdd [50, 50, 0], [], 0, "NONE"];
            [player, _vehicle] call _getIn;
            uiSleep 1;
            [_name + ": the player is in it", vehicle player isEqualTo _vehicle] call autotest_fnc_check;
            [_name] call autotest_helper_fnc_logRoof;
            [_name, _expected] call _check;
            isNil {
                moveOut player;
                player setPosATL autotest_base;
                player setVelocity [0, 0, 0];
            };
            deleteVehicle _vehicle;
            uiSleep 0.2;
        } forEach [
            ["car, driver",            "C_Hatchback_01_F",     { (_this select 0) moveInDriver (_this select 1) },     false],
            ["MRAP, driver",           "B_MRAP_01_F",          { (_this select 0) moveInDriver (_this select 1) },     false],
            ["helicopter, cargo",      "B_Heli_Transport_03_F", { (_this select 0) moveInCargo (_this select 1) },     false],
            ["pickup, driver",         "C_Offroad_01_F",       { (_this select 0) moveInDriver (_this select 1) },     false],
            ["pickup, on the back",    "C_Offroad_01_F",       { (_this select 0) moveInTurret [_this select 1, [0]] }, true ],
            ["quad bike",              "B_Quadbike_01_F",      { (_this select 0) moveInDriver (_this select 1) },     true ],
            ["open buggy, driver",     "B_LSV_01_unarmed_F",   { (_this select 0) moveInDriver (_this select 1) },     true ],
            ["parachute",              "Steerable_Parachute_F", { (_this select 1) setPosATL (autotest_base vectorAdd [50, 50, 200]); (_this select 0) moveInDriver (_this select 1) }, true ]
        ];

        private _tank = createVehicle ["B_MBT_01_cannon_F", autotest_base vectorAdd [50, 50, 0], [], 0, "NONE"];
        player moveInCommander _tank;
        uiSleep 1;
        ["tank, turned in", false] call _check;
        player action ["TurnOut", _tank];
        ["condition: the player turned out", [{ isTurnedOut player }, 8] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 1;
        ["tank, turned out", true] call _check;
        moveOut player;
        deleteVehicle _tank;
        player setPosATL autotest_base;
        uiSleep 1;
    }, 60],

    ["Blinks in a storm", {
        ["the setting is 100 % by default", storm_sfx_blink_set_strength, 1] call autotest_fnc_checkEqual;
        ["condition: the player can blink", [] call storm_sfx_blink_fnc_canBlink] call autotest_fnc_check;
        ["condition: the player is exposed", [player] call storm_core_fnc_isExposed] call autotest_fnc_check;

        private _start = diag_tickTime;
        ["blink_Often", 0, 1] call storm_core_fnc_request;
        ["a blink comes", [autotest_helper_fnc_blinks, 8] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["a storm doesn't begin with a blink", diag_tickTime - _start > 2.9, diag_tickTime - _start] call autotest_fnc_check;

        // in the middle of the blink of half a second
        uiSleep 0.18;
        private _display = call autotest_helper_fnc_blinkDisplay;
        ["there is a dark layer", !isNull _display] call autotest_fnc_check;
        private _dark = ctrlBackgroundColor (_display displayCtrl 1) param [3, 0];
        ["it is dark", _dark > 0.3 && { _dark < 0.81 }, _dark] call autotest_fnc_check;
        ["the blur is on", ppEffectEnabled storm_sfx_blink_blurHandle] call autotest_fnc_check;

        ["the blink ends", [{ !(call autotest_helper_fnc_blinks) }, 2] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 0.1;
        ["after a blink"] call autotest_helper_fnc_checkClear;

        // a preset that wants no pause at all
        private _starts = [20] call autotest_helper_fnc_countBlinks;
        ["several blinks in 20 seconds", count _starts > 3 && { count _starts < 7 }, count _starts] call autotest_fnc_check;
        private _pauses = [];
        { if ( _forEachIndex > 0 ) then { _pauses pushBack (_x - (_starts select (_forEachIndex - 1))) } } forEach _starts;
        ["at least 3 seconds between them", _pauses findIf { _x < 3 }, -1] call autotest_fnc_checkEqual;
        [format ["pauses: %1", _pauses]] call autotest_fnc_log;

        // the shortest pause is real time, also if the game runs faster
        setAccTime 4;
        _starts = [12] call autotest_helper_fnc_countBlinks;
        setAccTime 1;
        private _fast = false;
        { if ( _forEachIndex > 0 && { _x - (_starts select (_forEachIndex - 1)) < 3 } ) then { _fast = true } } forEach _starts;
        ["blinks at 4x speed", count _starts > 1, count _starts] call autotest_fnc_check;
        ["not more often at 4x speed", _fast, false] call autotest_fnc_checkEqual;
    }, 90],

    ["No blinks with protection or with the setting at 0", {
        player addGoggles "G_Combat";
        [{ !(call autotest_helper_fnc_blinks) }, 2] call autotest_fnc_waitFor;
        ["goggles", [8] call autotest_helper_fnc_countBlinks, []] call autotest_fnc_checkEqual;
        removeGoggles player;

        ["storm_sfx_blink_set_strength", 0, 0, "client"] call CBA_settings_fnc_set;
        if ( storm_sfx_blink_set_strength isNotEqualTo 0 ) exitWith { ["the setting is forced on this PC"] call autotest_fnc_skip };
        ["setting 0 %", [8] call autotest_helper_fnc_countBlinks, []] call autotest_fnc_checkEqual;

        ["storm_sfx_blink_set_strength", 0.5, 0, "client"] call CBA_settings_fnc_set;
        [autotest_helper_fnc_blinks, 8] call autotest_fnc_waitFor;
        private _darkness = -1;
        isNil { if ( call autotest_helper_fnc_blinks ) then { _darkness = storm_sfx_blink_blink get "darkness" } };
        ["setting 50 %: half as dark", abs (_darkness - 0.4) < 0.001, _darkness] call autotest_fnc_check;
        ["storm_sfx_blink_set_strength", 1, 0, "client"] call CBA_settings_fnc_set;
    }, 60],

    ["The picture always gets clear again", {
        // the same slot, but it doesn't blink by itself any more
        ["blink_Quiet", 0, 1] call storm_core_fnc_request;
        uiSleep 2;
        [{ !(call autotest_helper_fnc_blinks) }, 2] call autotest_fnc_waitFor;
        ["another preset keeps one timer", [storm_sfx_blink_fnc_tick] call autotest_helper_fnc_blinkHandlers, 1] call autotest_fnc_checkEqual;

        private _unit = createGroup civilian createUnit ["C_man_1", autotest_base vectorAdd [20, 20, 0], [], 0, "NONE"];
        private _player = player;

        {
            _x params ["_name", "_interrupt", "_undo"];
            [{ [] call storm_sfx_blink_fnc_canBlink }, 5] call autotest_fnc_waitFor;
            [1, 1, 2] call storm_sfx_blink_fnc_startBlink;
            uiSleep 0.3;
            [_name + ": condition: in the middle of a blink", call autotest_helper_fnc_blinks] call autotest_fnc_check;
            [_unit, _player] call _interrupt;
            uiSleep 0.3;
            // a blink of one second would still go on
            [_name] call autotest_helper_fnc_checkClear;
            [_unit, _player] call _undo;
            uiSleep 1;
        } forEach [
            ["pause menu",        { [] call storm_sfx_blink_fnc_endBlink }, {}],
            ["unconscious",       { player setUnconscious true },          { player setUnconscious false }],
            ["unconscious (ACE)", { player setVariable ["ACE_isUnconscious", true] }, { player setVariable ["ACE_isUnconscious", nil] }],
            ["map",               { openMap true },                        { openMap false }],
            ["another unit",      { selectPlayer (_this select 0) },       { selectPlayer (_this select 1) }],
            ["remote control",    { player remoteControl (_this select 0); (_this select 0) switchCamera "INTERNAL" }, { objNull remoteControl (_this select 0); player switchCamera "INTERNAL" }],
            ["Zeus",              {
                autotest_curator = createGroup sideLogic createUnit ["ModuleCurator_F", [0, 0, 0], [], 0, "NONE"];
                player assignCurator autotest_curator;
                [{ !isNull getAssignedCuratorLogic player }, 5] call autotest_fnc_waitFor;
                // this takes longer than the blink, so start another one
                [{ !(call autotest_helper_fnc_blinks) }, 2] call autotest_fnc_waitFor;
                [1, 1, 2] call storm_sfx_blink_fnc_startBlink;
                openCuratorInterface;
                [{ !isNull curatorCamera }, 5] call autotest_fnc_waitFor;
                ["Zeus can't blink", [] call storm_sfx_blink_fnc_canBlink, false] call autotest_fnc_checkEqual;
            }, {
                findDisplay 312 closeDisplay 2;
                [{ isNull curatorCamera }, 5] call autotest_fnc_waitFor;
                deleteVehicle autotest_curator;
                autotest_curator = nil;
            }]
        ];
        deleteVehicle _unit;
        ["the player is back", player, _player] call autotest_fnc_checkEqual;
        ["can blink again", [{ [] call storm_sfx_blink_fnc_canBlink }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;

        // the classes for the pause menu call the function
        {
            private _entry = getText (configFile >> "Extended_DisplayLoad_EventHandlers" >> _x >> "storm_sfx_blink");
            [_x + " ends a blink", "storm_sfx_blink_fnc_endBlink" in _entry, _entry] call autotest_fnc_check;
        } forEach ["RscDisplayInterrupt", "RscDisplayMPInterrupt"];
    }, 90],

    ["A script error leaves nothing behind", {
        [1, 1, 2] call storm_sfx_blink_fnc_startBlink;
        uiSleep 0.3;
        isNil {
            // as if the script had stopped with a fully dark screen
            [storm_sfx_blink_blink get "handle"] call CBA_fnc_removePerFrameHandler;
            ((call autotest_helper_fnc_blinkDisplay) displayCtrl 1) ctrlSetBackgroundColor [0, 0, 0, 1];
        };
        private _start = diag_tickTime;
        ["the game removes the dark layer", [{ isNull (call autotest_helper_fnc_blinkDisplay) }, 4] call autotest_fnc_waitFor] call autotest_fnc_check;
        [format ["after %1 s", diag_tickTime - _start]] call autotest_fnc_log;
        ["the timer cleans up the rest", [{ !(call autotest_helper_fnc_blinks) }, 4] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 0.1;
        ["afterwards"] call autotest_helper_fnc_checkClear;
    }],

    ["End of the storm in the middle of a blink", {
        private _blur = storm_sfx_blink_blurHandle;
        [1, 1, 2] call storm_sfx_blink_fnc_startBlink;
        uiSleep 0.1;
        ["condition: in the middle of a blink", call autotest_helper_fnc_blinks] call autotest_fnc_check;

        // a blink of one second would still go on
        [0] call storm_core_fnc_stop;
        uiSleep 0.4;
        call autotest_helper_fnc_checkNoBlinking;
        ["the blur is off", ppEffectEnabled _blur, false] call autotest_fnc_checkEqual;
        [] call autotest_helper_fnc_checkClean;
    }],

    ["Effects of other mods stay", {
        // somebody else already has the blur with the number that STORM tries first
        private _other = ppEffectCreate ["DynamicBlur", 440];
        _other ppEffectEnable true;

        ["blink_Bare", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        ["STORM has its own blur", storm_sfx_blink_blurHandle > _other, [storm_sfx_blink_blurHandle, _other]] call autotest_fnc_check;
        ["missing values come from the base class", ((storm_sfx_blink_slots get "blink") get "preset") get "pausemax", 60] call autotest_fnc_checkEqual;

        [2] call storm_core_fnc_stop;
        [5] call autotest_helper_fnc_checkClean;
        call autotest_helper_fnc_checkNoBlinking;
        ["the other blur is still on", ppEffectEnabled _other] call autotest_fnc_check;
        ppEffectDestroy _other;
    }],

    ["Put everything back", {
        params ["_ctx"];
        player setUnitLoadout (_ctx get "loadout");
        storm_core_classCache = nil;
        ["the loadout is back", goggles player, ((_ctx get "loadout") select 7)] call autotest_fnc_checkEqual;
    }]
]
