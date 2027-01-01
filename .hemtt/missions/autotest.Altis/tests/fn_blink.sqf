/*
* Author: Zorn
* The effect "blink" through the whole chain: the eye irritation, squinting, series of blinks, who blinks, the blink on
* the key, ACE goggles and KAT, the background setting, and that the picture always gets clear again.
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
// how far the lids are closed, 0 without lids and 1 closed
autotest_helper_fnc_lidHeight = {
    if ( isNil "storm_sfx_blink_lidsHandle" || { !ppEffectEnabled storm_sfx_blink_lidsHandle } ) exitWith { 0 };
    storm_sfx_blink_lids select 0
};

// nothing that runs every frame, no blur
autotest_helper_fnc_checkClear = {
    params ["_name"];
    [_name + ": no blink", call autotest_helper_fnc_blinks, false] call autotest_fnc_checkEqual;
    [_name + ": no handler for every frame", [storm_sfx_blink_fnc_blinkFrame] call autotest_helper_fnc_blinkHandlers, 0] call autotest_fnc_checkEqual;
    if ( !isNil "storm_sfx_blink_blurHandle" ) then {
        [_name + ": the blur is off", ppEffectEnabled storm_sfx_blink_blurHandle, false] call autotest_fnc_checkEqual;
    };
};

// the eyes have recovered and the timer has ended
autotest_helper_fnc_checkNoBlinking = {
    // first, because squinting blurs the picture until the eyes have recovered
    ["no timer left", [{ [storm_sfx_blink_fnc_tick] call autotest_helper_fnc_blinkHandlers isEqualTo 0 }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
    ["after the storm"] call autotest_helper_fnc_checkClear;
    ["no lids left", isNil "storm_sfx_blink_lidsHandle"] call autotest_fnc_check;
    private _variables = allVariables missionNamespace select {
        (_x select [0, 16]) == "storm_sfx_blink_" && { !("_fnc_" in toLowerANSI _x) } && { !isNil { missionNamespace getVariable _x } }
    };
    _variables = _variables apply { toLowerANSI _x };
    _variables sort true;
    ["only the settings are left", _variables, ["storm_sfx_blink_set_background", "storm_sfx_blink_set_strength"]] call autotest_fnc_checkEqual;
};

// lets the eyes recover at once, so that the timer can end
autotest_helper_fnc_freshEyes = {
    isNil {
        if ( !isNil "storm_sfx_blink_irritation" ) then { storm_sfx_blink_irritation = 0; storm_sfx_blink_grit = 0 };
        [true] call storm_sfx_blink_fnc_endBlink;
        storm_sfx_blink_keyLeft = nil;
        storm_sfx_blink_calmed = nil;
        if ( !isNil "storm_sfx_blink_series" ) then { [] call storm_sfx_blink_fnc_endSeries };
    };
};

// records every blink for some seconds: [start, series, depth, double]
autotest_helper_fnc_recordBlinks = {
    params ["_seconds"];
    private _blinks = [];
    private _end = diag_tickTime + _seconds;
    while { diag_tickTime < _end } do {
        isNil {
            if ( !(call autotest_helper_fnc_blinks) ) exitWith {};
            private _start = storm_sfx_blink_blink get "start";
            if ( _blinks findIf { (_x select 0) isEqualTo _start } < 0 ) then {
                _blinks pushBack [_start, storm_sfx_blink_blink get "series", storm_sfx_blink_blink get "depth", storm_sfx_blink_blink get "double"];
            };
        };
        uiSleep 0.01;
    };
    _blinks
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

[
    ["Presets", {
        params ["_ctx"];

        _ctx set ["loadout", getUnitLoadout player];
        removeGoggles player;
        removeHeadgear player;
        player setPosATL autotest_base;

        // storms of this suite. The effect presets Fast, Quiet and Bare exist only here
        storm_core_classCache = createHashMap;
        {
            storm_core_classCache set ["cfgstorms/blink_" + toLowerANSI _x, createHashMapFromArray [
                ["classname", "blink_" + _x], ["scope", 2], ["displayname", ""],
                ["blink", "storm_sfx_blink_" + _x]
            ]];
        } forEach ["Sand", "Snow", "Fast", "Quiet", "Bare"];

        {
            _x params ["_name", "_values"];
            storm_core_classCache set ["cfgstorm_effectpresets/storm_sfx_blink_" + toLowerANSI _name, createHashMapFromArray ([
                ["classname", "storm_sfx_blink_" + _name], ["scope", 2], ["effect", "blink"]
            ] + _values)];
        } forEach [
            // irritates fast, but a series still ends: 1 to 3 points per second during a series, 12.5 off per blink
            ["Fast",  [ ["irritation", 10], ["gogglesdust", 50] ]],
            // never irritates the eyes by itself
            ["Quiet", [ ["irritation", 0] ]],
            // like a class in a mission that doesn't inherit from the base class
            ["Bare",  []]
        ];

        private _names = "getText (_x >> 'effect') == 'blink' && { getNumber (_x >> 'scope') == 2 }" configClasses (configFile >> "CfgStorm_EffectPresets");
        _names = _names apply { configName _x };
        _names sort true;
        ["all presets", _names, ["storm_sfx_blink_Sand", "storm_sfx_blink_Snow", "storm_sfx_blink_Wind"]] call autotest_fnc_checkEqual;

        {
            private _preset = [_x] call storm_sfx_blink_fnc_getValues;
            [_x + ": exclusive slot", ([_x] call storm_core_fnc_resolveEffectPreset) param [1, ""], "blink"] call autotest_fnc_checkEqual;
            private _missing = ["irritation", "darkness", "blur", "gogglesdust", "signalmin", "signalmax"] select { !((_preset getOrDefault [_x, ""]) isEqualType 0) };
            [_x + ": all values are numbers", _missing, []] call autotest_fnc_checkEqual;
        } forEach _names;

        private _sand = ["storm_sfx_blink_Sand"] call storm_sfx_blink_fnc_getValues;
        private _snow = ["storm_sfx_blink_Snow"] call storm_sfx_blink_fnc_getValues;
        private _wind = ["storm_sfx_blink_Wind"] call storm_sfx_blink_fnc_getValues;
        ["sand irritates more than snow, snow more than wind",
            (_sand get "irritation") > (_snow get "irritation") && { (_snow get "irritation") > (_wind get "irritation") }
        ] call autotest_fnc_check;
        ["only the preset for wind follows it", [_sand, _snow, _wind] apply { _x get "signal" }, ["", "", "wind"]] call autotest_fnc_checkEqual;
        ["dust on goggles only in sand", [_sand get "gogglesdust" > 0, _snow get "gogglesdust", _wind get "gogglesdust"], [true, 0, 0]] call autotest_fnc_checkEqual;
    }],

    ["Lids and squinting", {
        private _closure = [0, 0.15, 0.3, 0.45, 0.725, 1, 2] apply { round (([_x] call storm_sfx_blink_fnc_getClosure) * 100) };
        ["a blink begins and ends with open eyes", _closure, [0, 50, 100, 100, 33, 0, 0]] call autotest_fnc_checkEqual;

        // a flutter that starts half closed and stays a bit closed, like the second blink of a double blink
        _closure = [0, 0.3, 0.45, 1] apply { round (([_x, 0.6, 0.4, 0.3] call storm_sfx_blink_fnc_getClosure) * 100) };
        ["from, depth and until", _closure, [40, 60, 60, 30]] call autotest_fnc_checkEqual;

        _closure = [0, 0.1, 0.2, 0.6, 1] apply { round (([_x, 1, 0, 0, 0.2, 0.6] call storm_sfx_blink_fnc_getClosure) * 100) };
        ["closing and closed parts of a blink", _closure, [0, 50, 100, 100, 0]] call autotest_fnc_checkEqual;

        private _squint = [0, 20, 60, 100, 200] apply { round (([_x] call storm_sfx_blink_fnc_getSquint) * 1000) };
        ["squinting from 20 on, clearly visible at 60", _squint, [0, 0, 424, 600, 600]] call autotest_fnc_checkEqual;

        // [half the width, half the height] of the ellipse
        private _fnc_shape = { (([_this, 0.9] call storm_sfx_blink_fnc_getLids) select 6) select [0, 2] };
        (0 call _fnc_shape) params ["_width", "_height"];
        // the corner of the screen is at 0.5, 0.5
        private _corner = sqrt ((0.5 / _width) ^ 2 + (0.5 / _height) ^ 2) ^ ((([0, 0.9] call storm_sfx_blink_fnc_getLids) select 6) select 6);
        ["open eyes: the corners of the screen stay bright", _corner < 0.02, _corner] call autotest_fnc_check;
        ["closed eyes: nothing is left open", (1 call _fnc_shape) select 1, 0] call autotest_fnc_checkEqual;
        private _heights = [0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1] apply { (_x call _fnc_shape) select 1 };
        private _sorted = +_heights;
        _sorted sort false;
        ["they close evenly", _heights, _sorted] call autotest_fnc_checkEqual;
        private _widths = [0.2, 0.4, 0.6, 0.8] apply { (_x call _fnc_shape) select 0 };
        _sorted = +_widths;
        _sorted sort false;
        ["and get narrower", _widths isEqualTo _sorted && { (_widths select 2) < 0.9 * (_widths select 1) }, _widths] call autotest_fnc_check;
    }],

    ["Storm and wind: the stronger counts", {
        private _sand = ["storm_sfx_blink_Sand"] call storm_sfx_blink_fnc_getValues;
        storm_sfx_blink_slots = createHashMapFromArray [["blink", ["storm_sfx_blink_Sand", _sand, 0.5]]];
        private _fnc_source = { ([] call storm_sfx_blink_fnc_getSource) params [["_name", ""], "", ["_intensity", 0]]; [_name, _intensity] };
        [15] call autotest_helper_fnc_windSignal;
        ["the storm alone", call _fnc_source, ["storm_sfx_blink_Sand", 0.5]] call autotest_fnc_checkEqual;

        storm_sfx_blink_set_background = true;
        ["the storm irritates more than strong wind", call _fnc_source, ["storm_sfx_blink_Sand", 0.5]] call autotest_fnc_checkEqual;

        (storm_sfx_blink_slots get "blink") set [2, 0.1];
        ["strong wind irritates more than a weak storm", call _fnc_source, ["storm_sfx_blink_Wind", 1]] call autotest_fnc_checkEqual;
        [6] call autotest_helper_fnc_windSignal;
        ["up to signalMin, the wind irritates nothing", call _fnc_source, ["storm_sfx_blink_Sand", 0.1]] call autotest_fnc_checkEqual;

        storm_sfx_blink_set_background = false;
        storm_sfx_blink_slots = nil;
        [15] call autotest_helper_fnc_windSignal;
        ["nothing irritates the eyes", [] call storm_sfx_blink_fnc_getSource, []] call autotest_fnc_checkEqual;
        [] call autotest_helper_fnc_windSignal;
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

    // the positions of a moving vehicle and of the people in it are not from the same moment, so the line can miss the roof
    ["Inside and outside while driving", {
        player allowDamage false;
        {
            _x params ["_name", "_class", "_getIn", "_expected"];
            private _vehicle = createVehicle [_class, autotest_base, [], 0, "NONE"];
            _vehicle allowDamage false;
            _vehicle setDir 130;
            [player, _vehicle] call _getIn;
            uiSleep 1;
            [_name + ": the player is in it", vehicle player isEqualTo _vehicle] call autotest_fnc_check;
            autotest_driving = [_vehicle, _expected, 0, 0];
            private _handle = addMissionEventHandler ["EachFrame", {
                autotest_driving params ["_vehicle", "_expected", "_frames", "_wrong"];
                _vehicle setVelocityModelSpace [0, 25, (velocityModelSpace _vehicle) select 2];
                autotest_driving set [2, _frames + 1];
                if ( ([player] call storm_core_fnc_isOutside) isNotEqualTo _expected ) then { autotest_driving set [3, _wrong + 1] };
            }];
            uiSleep 2.5;
            removeMissionEventHandler ["EachFrame", _handle];
            autotest_driving params ["", "", "_frames", "_wrong"];
            [_name + ": condition: enough frames", _frames > 20, _frames] call autotest_fnc_check;
            [_name + format [": wrong frames of %1 at 25 m/s", _frames], _wrong, 0] call autotest_fnc_checkEqual;
            isNil {
                moveOut player;
                player setPosATL autotest_base;
                player setVelocity [0, 0, 0];
            };
            deleteVehicle _vehicle;
            uiSleep 0.5;
        } forEach [
            ["car, driver",         "C_Hatchback_01_F", { (_this select 0) moveInDriver (_this select 1) },     false],
            ["MRAP, driver",        "B_MRAP_01_F",      { (_this select 0) moveInDriver (_this select 1) },     false],
            ["pickup, driver",      "C_Offroad_01_F",   { (_this select 0) moveInDriver (_this select 1) },     false],
            ["pickup, on the back", "C_Offroad_01_F",   { (_this select 0) moveInTurret [_this select 1, [0]] }, true ]
        ];
        autotest_driving = nil;
        player allowDamage true;
        // on both feet with the rifle in the hands, as before: a later test aims
        player switchMove "";
        player selectWeapon primaryWeapon player;
        uiSleep 1;
    }, 60],

    ["Irritation, squinting and series of blinks", {
        ["the setting is 100 % by default", storm_sfx_blink_set_strength, 1] call autotest_fnc_checkEqual;
        ["condition: the player can blink", [] call storm_sfx_blink_fnc_canBlink] call autotest_fnc_check;
        ["condition: the player is exposed", [player] call storm_core_fnc_isExposed] call autotest_fnc_check;

        autotest_katEvents = [];
        private _kat = ["ace_goggles_effect", { autotest_katEvents pushBack _this }] call CBA_fnc_addEventHandler;

        private _start = diag_tickTime;
        ["blink_Fast", 0, 1] call storm_core_fnc_request;
        ["the timer starts", [{ !isNil "storm_sfx_blink_irritation" }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 2;
        ["the eyes get irritated", storm_sfx_blink_irritation > 5, storm_sfx_blink_irritation] call autotest_fnc_check;
        ["no blink below 70", call autotest_helper_fnc_blinks, false] call autotest_fnc_checkEqual;

        storm_sfx_blink_irritation = 50;
        uiSleep 0.6;
        private _lid = call autotest_helper_fnc_lidHeight;
        ["at 50 the lids are a bit closed", _lid > 0.28 && { _lid < 0.48 }, _lid] call autotest_fnc_check;

        // a storm never begins with a blink
        storm_sfx_blink_irritation = 69.5;
        ["a series starts at 70", [autotest_helper_fnc_blinks, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["not in the first 3 seconds of the storm", diag_tickTime - _start > 2.9, diag_tickTime - _start] call autotest_fnc_check;
        ["KAT gets dust once per series", autotest_katEvents, [[player, "dust"]]] call autotest_fnc_checkEqual;

        private _blinks = [25] call autotest_helper_fnc_recordBlinks;
        [format ["blinks: %1", _blinks apply { [(_x select 0) - _start, _x select 1, _x select 3] }]] call autotest_fnc_log;
        private _series = [];
        { _series pushBackUnique (_x select 1) } forEach _blinks;
        ["several series in 25 seconds", count _series > 1, count _series] call autotest_fnc_check;
        ["some series have more than one blink", _series findIf { private _id = _x; ({ (_x select 1) isEqualTo _id } count _blinks) > 1 } >= 0] call autotest_fnc_check;
        // the first series may have ended before the recording
        ["one KAT event per series", count autotest_katEvents in [count _series, count _series + 1], [count autotest_katEvents, count _series]] call autotest_fnc_check;

        private _between = [];
        private _inside = [];
        private _fastInRow = 0;
        private _maxFastInRow = 0;
        {
            if ( _forEachIndex isEqualTo 0 ) then { continue };
            private _previous = _blinks select (_forEachIndex - 1);
            private _gap = (_x select 0) - (_previous select 0);
            if ( (_x select 1) isNotEqualTo (_previous select 1) ) then { _between pushBack _gap; _fastInRow = 0; continue };
            _inside pushBack _gap;
            if ( _previous select 3 ) then { _fastInRow = _fastInRow + 1 } else { _fastInRow = 0 };
            _maxFastInRow = _maxFastInRow max _fastInRow;
        } forEach _blinks;
        [format ["gaps inside a series: %1, between series: %2", _inside, _between]] call autotest_fnc_log;
        ["at least 3 seconds between two series", _between findIf { _x < 3 }, -1] call autotest_fnc_checkEqual;
        ["inside a series, blinks may come faster", _inside findIf { _x < 3 } >= 0] call autotest_fnc_check;
        ["never two double blinks in a row", _maxFastInRow <= 1, _maxFastInRow] call autotest_fnc_check;

        // the shortest pause between series is real time, also if the game runs faster
        setAccTime 4;
        _blinks = [10] call autotest_helper_fnc_recordBlinks;
        setAccTime 1;
        private _fast = false;
        { if ( _forEachIndex > 0 && { (_x select 1) isNotEqualTo (_blinks select (_forEachIndex - 1) select 1) } && { (_x select 0) - (_blinks select (_forEachIndex - 1) select 0) < 3 } ) then { _fast = true } } forEach _blinks;
        ["blinks at 4x speed", count _blinks > 0, count _blinks] call autotest_fnc_check;
        ["series not more often at 4x speed", _fast, false] call autotest_fnc_checkEqual;

        ["ace_goggles_effect", _kat] call CBA_fnc_removeEventHandler;
        autotest_katEvents = nil;
    }, 90],

    ["Tears and aiming", {
        call autotest_helper_fnc_freshEyes;
        ["blink_Fast", 0, 1] call storm_core_fnc_request;
        ["the timer runs", [{ !isNil "storm_sfx_blink_tearsHandle" }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        storm_sfx_blink_irritation = 0;
        uiSleep 0.6;
        ["fresh eyes have no tears", ppEffectEnabled storm_sfx_blink_tearsHandle, false] call autotest_fnc_checkEqual;

        private _view = cameraView;
        [format ["before aiming: weapon '%1' of '%2', lowered %3, animation %4, view %5, on %6, focus %7", currentWeapon player, primaryWeapon player, weaponLowered player, animationState player, _view, cameraOn, isGameFocused]] call autotest_fnc_log;
        player switchCamera "GUNNER";
        ["condition: the player aims", [{ [] call storm_sfx_blink_fnc_isAiming }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
        // the shortest pause between two series is over
        storm_sfx_blink_lastSeries = -1e6;
        storm_sfx_blink_held = 0;
        storm_sfx_blink_irritation = 90;
        private _start = diag_tickTime;
        uiSleep 4;
        ["irritated eyes have tears", ppEffectEnabled storm_sfx_blink_tearsHandle] call autotest_fnc_check;
        ["no blink while aiming", call autotest_helper_fnc_blinks || storm_sfx_blink_series, false] call autotest_fnc_checkEqual;
        ["in the end the eyes have to blink", [autotest_helper_fnc_blinks, 8] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _duration = 0;
        isNil { if ( call autotest_helper_fnc_blinks ) then { _duration = storm_sfx_blink_blink get "duration" } };
        ["after about 8 seconds", diag_tickTime - _start > 7 && { diag_tickTime - _start < 10 }, diag_tickTime - _start] call autotest_fnc_check;
        ["with a long blink", _duration >= 0.65, _duration] call autotest_fnc_check;

        // no longer aiming: what was held back comes at once
        call autotest_helper_fnc_freshEyes;
        storm_sfx_blink_held = 0;
        storm_sfx_blink_lastSeries = -1e6;
        storm_sfx_blink_irritation = 90;
        uiSleep 2;
        ["no blink while aiming again", call autotest_helper_fnc_blinks, false] call autotest_fnc_checkEqual;
        player switchCamera _view;
        ["the blink comes after aiming", [autotest_helper_fnc_blinks, 2] call autotest_fnc_waitFor] call autotest_fnc_check;
        call autotest_helper_fnc_freshEyes;
    }, 60],

    ["The lids waver, and the picture gets blurred", {
        call autotest_helper_fnc_freshEyes;
        private _offsets = [];
        isNil {
            private _before = storm_sfx_blink_irritation;
            storm_sfx_blink_irritation = 60;
            for "_i" from 1 to 200 do {
                // as if every one of them was over at once
                storm_sfx_blink_waver = [[0, 0, 0, 0], +(missionNamespace getVariable ["storm_sfx_blink_waver", [0, 0, 0, 0]])] select (_i > 1);
                storm_sfx_blink_waver set [3, 0];
                [] call storm_sfx_blink_fnc_updateWaver;
                _offsets pushBack (([] call storm_sfx_blink_fnc_getSquint) - 0.4243);
            };
            storm_sfx_blink_irritation = _before;
            storm_sfx_blink_waver = nil;
        };
        ["never more than 5 %", selectMax (_offsets apply { abs _x }) <= 0.0501, [selectMin _offsets, selectMax _offsets]] call autotest_fnc_check;
        ["in both directions", selectMin _offsets < -0.02 && { selectMax _offsets > 0.02 }, [selectMin _offsets, selectMax _offsets]] call autotest_fnc_check;

        private _blurs = [];
        isNil {
            private _before = storm_sfx_blink_irritation;
            { storm_sfx_blink_irritation = _x; _blurs pushBack round (100 * ([] call storm_sfx_blink_fnc_getBlur)) } forEach [0, 20, 60, 100];
            storm_sfx_blink_irritation = _before;
        };
        ["the blur grows with the irritation", _blurs, [0, 0, 28, 80]] call autotest_fnc_checkEqual;
    }],

    ["Grit and rubbing the eyes", {
        call autotest_helper_fnc_freshEyes;
        ["blink_Fast", 0, 1] call storm_core_fnc_request;
        ["the timer runs", [{ !isNil "storm_sfx_blink_grit" }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        storm_sfx_blink_grit = 0;
        storm_sfx_blink_irritation = 20;
        uiSleep 1.1;
        ["no grit below 50", storm_sfx_blink_grit, 0] call autotest_fnc_checkEqual;
        // no series in the way
        storm_sfx_blink_lastSeries = diag_tickTime + 1000;
        storm_sfx_blink_irritation = 60;
        uiSleep 2.1;
        ["grit above 50", storm_sfx_blink_grit > 3 && { storm_sfx_blink_grit < 8 }, storm_sfx_blink_grit] call autotest_fnc_check;

        private _low = -1;
        isNil {
            storm_sfx_blink_grit = 45;
            storm_sfx_blink_irritation = 50;
            [20] call storm_sfx_blink_fnc_relieve;
            _low = storm_sfx_blink_irritation;
        };
        ["blinking doesn't get below the grit", _low, 45] call autotest_fnc_checkEqual;

        player addGoggles "G_Combat";
        ["no rubbing with goggles", [] call storm_sfx_blink_fnc_rubEyes, false] call autotest_fnc_checkEqual;
        removeGoggles player;

        private _result = [];
        isNil {
            storm_sfx_blink_lastRub = nil;
            storm_sfx_blink_grit = 45;
            storm_sfx_blink_irritation = 90;
            private _isRubbed = [] call storm_sfx_blink_fnc_rubEyes;
            _result = [_isRubbed, storm_sfx_blink_grit, storm_sfx_blink_irritation, call autotest_helper_fnc_blinks, [] call storm_sfx_blink_fnc_rubEyes];
        };
        ["rubbing takes the grit out and closes the eyes, not twice in a row", _result, [true, 0, 50, true, false]] call autotest_fnc_checkEqual;
        ["the eyes open again", [{ !(call autotest_helper_fnc_blinks) }, 2] call autotest_fnc_waitFor] call autotest_fnc_check;

        private _actions = missionNamespace getVariable ["ace_interact_menu_ActSelfNamespace", createHashMap];
        ["the ACE action is there", "storm_sfx_blink_rubEyes" in str (_actions getOrDefault [typeOf player, []])] call autotest_fnc_check;
        call autotest_helper_fnc_freshEyes;
    }, 40],

    ["Protection, cover and the setting", {
        call autotest_helper_fnc_freshEyes;
        storm_sfx_blink_irritation = 50;
        player addGoggles "G_Combat";
        uiSleep 2.1;
        ["with goggles the eyes recover", storm_sfx_blink_irritation < 49, storm_sfx_blink_irritation] call autotest_fnc_check;

        // ACE: dust on the goggles instead
        if ( isNil "ace_goggles_fnc_applyDustEffect" || { !(missionNamespace getVariable ["ace_goggles_effects", 0] in [2, 3]) } ) then {
            ["ACE goggles aren't loaded or their effects are off"] call autotest_fnc_log;
        } else {
            ["condition: ACE sees the goggles", [player] call ace_goggles_fnc_isGogglesVisible] call autotest_fnc_check;
            storm_sfx_blink_dust = 0;
            uiSleep 1.1;
            ["with goggles the dust counter fills", storm_sfx_blink_dust > 20, storm_sfx_blink_dust] call autotest_fnc_check;
            storm_sfx_blink_dust = 99;
            uiSleep 0.6;
            ["at 100, ACE gets the dust and the counter starts again", storm_sfx_blink_dust < 30, storm_sfx_blink_dust] call autotest_fnc_check;
            ["ACE shows its dust on the lens", !isNull (uiNamespace getVariable ["ace_goggles_DisplayEffects", displayNull])] call autotest_fnc_check;
        };
        removeGoggles player;
        storm_sfx_blink_dust = 0;
        uiSleep 1.1;
        ["without goggles no dust on the lens", storm_sfx_blink_dust, 0] call autotest_fnc_checkEqual;

        ["storm_sfx_blink_set_strength", 0, 0, "client"] call CBA_settings_fnc_set;
        if ( storm_sfx_blink_set_strength isNotEqualTo 0 ) exitWith { ["the setting is forced on this PC"] call autotest_fnc_skip };
        storm_sfx_blink_irritation = 30;
        uiSleep 2.1;
        ["setting 0 %: the eyes only recover", storm_sfx_blink_irritation < 30, storm_sfx_blink_irritation] call autotest_fnc_check;
        ["setting 0 %: no lids", call autotest_helper_fnc_lidHeight, 0] call autotest_fnc_checkEqual;
        storm_sfx_blink_irritation = 90;
        ["setting 0 %: no blinks", [6] call autotest_helper_fnc_recordBlinks, []] call autotest_fnc_checkEqual;

        // half the setting, half as dark: also in a series, where the eyes squint
        ["storm_sfx_blink_set_strength", 0.5, 0, "client"] call CBA_settings_fnc_set;
        call autotest_helper_fnc_freshEyes;
        isNil {
            storm_sfx_blink_irritation = 90;
            storm_sfx_blink_series = true;
            storm_sfx_blink_seriesId = (missionNamespace getVariable ["storm_sfx_blink_seriesId", 0]) + 1;
            [storm_sfx_blink_seriesId] call storm_sfx_blink_fnc_nextBlink;
        };
        ["condition: a blink of the series", call autotest_helper_fnc_blinks] call autotest_fnc_check;
        private _darkness = -1;
        isNil { if ( call autotest_helper_fnc_blinks ) then { _darkness = storm_sfx_blink_blink get "darkness" } };
        ["setting 50 %: half as dark", abs (_darkness - 0.4) < 0.001, _darkness] call autotest_fnc_check;
        call autotest_helper_fnc_freshEyes;
        ["storm_sfx_blink_set_strength", 1, 0, "client"] call CBA_settings_fnc_set;

        // closed lids have the darkness of the blink, not that of squinting
        isNil {
            [1, 1, 0, 0, 0.4, 0] call storm_sfx_blink_fnc_startBlink;
            storm_sfx_blink_blink set ["closed", 0.2];
            storm_sfx_blink_blink set ["opens", 0.7];
        };
        uiSleep 0.38;
        private _alpha = (missionNamespace getVariable ["storm_sfx_blink_lids", [0, -1]]) select 1;
        ["closed lids", call autotest_helper_fnc_lidHeight > 0.8, call autotest_helper_fnc_lidHeight] call autotest_fnc_check;
        ["as dark as the blink", abs (_alpha - 0.4) < 0.01, _alpha] call autotest_fnc_check;
        call autotest_helper_fnc_freshEyes;
    }, 60],

    ["Blink on the key", {
        // from here on the storm doesn't irritate the eyes any more, they only recover
        ["blink_Quiet", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        call autotest_helper_fnc_freshEyes;
        storm_sfx_blink_irritation = 0;
        ["the key blinks", [] call storm_sfx_blink_fnc_keyBlink] call autotest_fnc_check;
        ["a blink runs", call autotest_helper_fnc_blinks] call autotest_fnc_check;
        ["not during a blink", [] call storm_sfx_blink_fnc_keyBlink, false] call autotest_fnc_checkEqual;
        private _blinks = [4.5] call autotest_helper_fnc_recordBlinks;
        ["one press makes 2 to 4 blinks", count _blinks >= 2 && { count _blinks <= 4 }, count _blinks] call autotest_fnc_check;
        ["then it is over", isNil "storm_sfx_blink_keyLeft" && { !(call autotest_helper_fnc_blinks) }] call autotest_fnc_check;

        // the relief of single blinks, without the recovery by the timer in between
        private _relief = [];
        isNil {
            for "_i" from 1 to 20 do {
                storm_sfx_blink_irritation = 50;
                storm_sfx_blink_keyLeft = 1;
                [] call storm_sfx_blink_fnc_nextKeyBlink;
                [] call storm_sfx_blink_fnc_endBlink;
                _relief pushBack (50 - storm_sfx_blink_irritation);
            };
        };
        ["each one eases the eyes by 4 to 8 points", selectMin _relief >= 4 && { selectMax _relief <= 8 }, [selectMin _relief, selectMax _relief]] call autotest_fnc_check;

        // the irritation comes back slowly
        private _calm = [];
        isNil {
            { storm_sfx_blink_calmed = [diag_tickTime - _x, 6]; _calm pushBack round (100 * ([] call storm_sfx_blink_fnc_getCalm)) } forEach [0, 3, 6, 60];
        };
        ["after a blink the irritation counts 10 %, and all of it when its time is over", _calm, [10, 55, 100, 100]] call autotest_fnc_checkEqual;

        ["not again within a second", [] call storm_sfx_blink_fnc_keyBlink, false] call autotest_fnc_checkEqual;
        uiSleep 1.1;
        ["after a second it works again", [] call storm_sfx_blink_fnc_keyBlink] call autotest_fnc_check;
        [{ isNil "storm_sfx_blink_keyLeft" }, 6] call autotest_fnc_waitFor;
        storm_sfx_blink_irritation = 0;
        uiSleep 0.6;
        ["key blinks have no blur", ppEffectEnabled storm_sfx_blink_blurHandle, false] call autotest_fnc_checkEqual;
        ["the key exists", !isNil { ["storm - SFX Blink", "storm_sfx_blink_key_blink"] call CBA_fnc_getKeybind }] call autotest_fnc_check;
        call autotest_helper_fnc_freshEyes;
    }],

    ["Fresh eyes for another unit", {
        storm_sfx_blink_irritation = 60;
        private _player = player;
        private _unit = createGroup civilian createUnit ["C_man_1", autotest_base vectorAdd [20, 20, 0], [], 0, "NONE"];
        selectPlayer _unit;
        ["the irritation is gone", [{ storm_sfx_blink_irritation isEqualTo 0 }, 2] call autotest_fnc_waitFor] call autotest_fnc_check;
        selectPlayer _player;
        deleteVehicle _unit;
        uiSleep 0.6;
        ["and gone again on the way back", storm_sfx_blink_irritation < 2, storm_sfx_blink_irritation] call autotest_fnc_check;
    }],

    ["The picture always gets clear again", {
        ["another preset keeps one timer", [storm_sfx_blink_fnc_tick] call autotest_helper_fnc_blinkHandlers, 1] call autotest_fnc_checkEqual;

        private _unit = createGroup civilian createUnit ["C_man_1", autotest_base vectorAdd [20, 20, 0], [], 0, "NONE"];
        private _player = player;

        {
            _x params ["_name", "_interrupt", "_undo"];
            [{ [] call storm_sfx_blink_fnc_canBlink }, 5] call autotest_fnc_waitFor;
            [1, 1, 0, 0, 1, 2] call storm_sfx_blink_fnc_startBlink;
            uiSleep 0.3;
            [_name + ": condition: in the middle of a blink", call autotest_helper_fnc_blinks] call autotest_fnc_check;
            [_unit, _player] call _interrupt;
            uiSleep 0.3;
            // a blink of one second would still go on
            [_name] call autotest_helper_fnc_checkClear;
            [_name + ": the lids are open", call autotest_helper_fnc_lidHeight, 0] call autotest_fnc_checkEqual;
            [_unit, _player] call _undo;
            uiSleep 1;
        } forEach [
            ["pause menu",        { [true] call storm_sfx_blink_fnc_endBlink }, {}],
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
                [1, 1, 0, 0, 1, 2] call storm_sfx_blink_fnc_startBlink;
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

        // squinting is gone at once, too, and frozen meanwhile while something irritates the eyes
        private _quiet = (storm_sfx_blink_slots get "blink") select 1;
        _quiet set ["irritation", 0.01];
        storm_sfx_blink_irritation = 60;
        uiSleep 0.6;
        ["condition: squinting", call autotest_helper_fnc_lidHeight > 0] call autotest_fnc_check;
        openMap true;
        uiSleep 0.6;
        ["no lids on the map", call autotest_helper_fnc_lidHeight, 0] call autotest_fnc_checkEqual;
        private _frozen = storm_sfx_blink_irritation;
        uiSleep 1.1;
        ["the irritation is frozen", storm_sfx_blink_irritation, _frozen] call autotest_fnc_checkEqual;
        _quiet set ["irritation", 0];
        uiSleep 1.1;
        ["once nothing irritates them, the eyes recover on the map too", storm_sfx_blink_irritation < _frozen - 5, [_frozen, storm_sfx_blink_irritation]] call autotest_fnc_check;
        openMap false;
        call autotest_helper_fnc_freshEyes;
    }, 90],

    ["A script error leaves nothing behind", {
        [1, 1, 0, 0, 1, 2] call storm_sfx_blink_fnc_startBlink;
        uiSleep 0.3;
        isNil {
            // as if the script had stopped with the lids fully closed
            [storm_sfx_blink_blink get "handle"] call CBA_fnc_removePerFrameHandler;
            [1, 1] call storm_sfx_blink_fnc_showLids;
        };
        private _start = diag_tickTime;
        ["the lids are gone", [{ call autotest_helper_fnc_lidHeight isEqualTo 0 }, 4] call autotest_fnc_waitFor] call autotest_fnc_check;
        [format ["after %1 s", diag_tickTime - _start]] call autotest_fnc_log;
        ["the timer cleans up the rest", [{ !(call autotest_helper_fnc_blinks) }, 4] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 0.1;
        ["afterwards"] call autotest_helper_fnc_checkClear;

        // the timer stops as well, with the lids at their worst
        isNil {
            [storm_sfx_blink_tickHandle] call CBA_fnc_removePerFrameHandler;
            [1, 1] call storm_sfx_blink_fnc_showLids;
        };
        ["condition: the lids are closed", call autotest_helper_fnc_lidHeight > 0.8] call autotest_fnc_check;
        ["their own timer removes them after 2 seconds", [{ isNil "storm_sfx_blink_lidsHandle" }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
        storm_sfx_blink_tickHandle = [storm_sfx_blink_fnc_tick, 0.5] call CBA_fnc_addPerFrameHandler;
    }],

    ["End of the storm in the middle of a blink", {
        call autotest_helper_fnc_freshEyes;
        [1, 1, 0, 0, 1, 2] call storm_sfx_blink_fnc_startBlink;
        uiSleep 0.1;
        ["condition: in the middle of a blink", call autotest_helper_fnc_blinks] call autotest_fnc_check;
        [0] call storm_core_fnc_stop;
        ["the blink ends by itself", [{ !(call autotest_helper_fnc_blinks) }, 2] call autotest_fnc_waitFor] call autotest_fnc_check;
        call autotest_helper_fnc_checkNoBlinking;
        [] call autotest_helper_fnc_checkClean;
    }],

    ["Irritated eyes after the storm and in strong wind", {
        ["blink_Fast", 0, 1] call storm_core_fnc_request;
        [{ !isNil "storm_sfx_blink_irritation" }, 5] call autotest_fnc_waitFor;
        // badly irritated eyes (below a series): the stormPresets suite gives every storm 25 s to clean up
        storm_sfx_blink_irritation = 50;
        [0] call storm_core_fnc_stop;
        uiSleep 1;
        ["the eyes recover after the storm", [storm_sfx_blink_fnc_tick] call autotest_helper_fnc_blinkHandlers, 1] call autotest_fnc_checkEqual;
        private _start = diag_tickTime;
        ["within 15 s nothing is left of them", [{ isNil "storm_sfx_blink_irritation" }, 15] call autotest_fnc_waitFor, diag_tickTime - _start] call autotest_fnc_check;
        call autotest_helper_fnc_checkNoBlinking;

        private _wind = wind;
        ["storm_sfx_blink_set_background", true, 0, "server"] call CBA_settings_fnc_set;
        if !( storm_sfx_blink_set_background ) exitWith { ["the setting is forced on this PC"] call autotest_fnc_skip };
        // the weather suite starts ACE's wind simulation, which would replace this wind every second
        private _aceBefore = missionNamespace getVariable ["ace_weather_disableWindSimulation", false];
        ace_weather_disableWindSimulation = true;
        setWind [20, 0, true];
        ["the setting starts the timer", [{ !isNil "storm_sfx_blink_irritation" }, 2] call autotest_fnc_waitFor] call autotest_fnc_check;
        // the engine can need some seconds for the wind
        ["condition: strong wind", [{ vectorMagnitude wind > 10 }, 15] call autotest_fnc_waitFor, wind] call autotest_fnc_check;
        uiSleep 2.1;
        ["strong wind irritates the eyes without a storm", storm_sfx_blink_irritation > 0, storm_sfx_blink_irritation] call autotest_fnc_check;
        setWind [0, 0, true];
        ["condition: no strong wind", [{ vectorMagnitude wind < 6 }, 15] call autotest_fnc_waitFor, wind] call autotest_fnc_check;
        // a value that needs more than one tick to recover
        storm_sfx_blink_irritation = 50;
        private _before = storm_sfx_blink_irritation;
        uiSleep 1.1;
        ["without wind they recover", storm_sfx_blink_irritation < _before, [_before, storm_sfx_blink_irritation]] call autotest_fnc_check;

        ["storm_sfx_blink_set_background", false, 0, "server"] call CBA_settings_fnc_set;
        call autotest_helper_fnc_freshEyes;
        call autotest_helper_fnc_checkNoBlinking;
        setWind [_wind select 0, _wind select 1, true];
        ace_weather_disableWindSimulation = _aceBefore;
    }],

    ["Effects of other mods stay", {
        // somebody else already has the blur with the number that STORM tries first
        private _other = ppEffectCreate ["DynamicBlur", 440];
        _other ppEffectEnable true;

        ["blink_Bare", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        ["STORM has its own blur", storm_sfx_blink_blurHandle > _other, [storm_sfx_blink_blurHandle, _other]] call autotest_fnc_check;
        ["missing values come from the base class", ((storm_sfx_blink_slots get "blink") select 1) get "irritation", 2] call autotest_fnc_checkEqual;

        [2] call storm_core_fnc_stop;
        [5] call autotest_helper_fnc_checkClean;
        call autotest_helper_fnc_freshEyes;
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
