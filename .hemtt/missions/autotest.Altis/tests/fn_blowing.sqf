/*
* Author: Zorn
* The effects "blowing" and "plumes": presets, what the server asks for, the spots of the streamers, how many a group gets, when they are
* dropped, the bursts on the client, how a streak flies, and the cleanup. The plumes share most of it, so their tests only cover what is
* different: kinds of cloud, free places without even ground, and the limit for many of them. How places are chosen and sent is tested in the suite "placement", and that two clients have the
* same spots and bursts in the mission mptest.VR. What the streaks look like is nothing a test can tell.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["blowing"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

#define SAND "storm_fx_blowing_SandStreamers"
#define SNOW "storm_fx_blowing_SnowStreamers"
#define SAND_PLUMES "storm_fx_blowing_SandPlumes"
#define SNOW_PLUMES "storm_fx_blowing_SnowPlumes"
// seconds that the way of a plume has to be free
#define FREE_TIME 1.5
// see storm_fx_blowing_fnc_findPlaces
#define BUMP 0.3
#define RISE_MAX 0.12
#define FALL_MAX 0.25
// life of a streak: shortest, and lifeTime + lifeTimeVar of the class
#define LIFE_MIN 1.5
#define LIFE_MAX 5.3

// spots that the server holds, and sources of the client: key -> [[burst], [source, ...]]
autotest_helper_fnc_blowingActive = {
    (storm_core_placement_server getOrDefault ["streamers", createHashMap]) getOrDefault ["active", []]
};
autotest_helper_fnc_blowingShown = {
    (storm_core_placement_client getOrDefault ["streamers", createHashMap]) getOrDefault ["shown", createHashMap]
};

autotest_helper_fnc_plumesActive = {
    (storm_core_placement_server getOrDefault ["plumes", createHashMap]) getOrDefault ["active", []]
};
autotest_helper_fnc_plumesShown = {
    (storm_core_placement_client getOrDefault ["plumes", createHashMap]) getOrDefault ["shown", createHashMap]
};

// Turns the wind, and waits for it. ACE is paused until blowingWindBack: the weather suite starts its simulation, which replaces the wind
// every second. A gust that the engine has drawn in a suite before stays on top of the wind, and no script can remove it (see "Wind and gusts" in
// WEATHER-ENGINE.md). So it is measured and taken off
autotest_helper_fnc_blowingWind = {
    params ["_speed", "_direction"];
    if ( isNil "autotest_blowingWindBefore" ) then {
        autotest_blowingWindBefore = [wind, missionNamespace getVariable ["ace_weather_disableWindSimulation", false]];
        autotest_blowingGust = [0, 0, 0];
    };
    ace_weather_disableWindSimulation = true;

    private _wanted = [_speed * sin _direction, _speed * cos _direction, 0];
    private _end = diag_tickTime + 8;
    private _isThere = false;
    while { !_isThere && { diag_tickTime < _end } } do {
        private _set = _wanted vectorDiff autotest_blowingGust;
        setWind [_set select 0, _set select 1, true];
        // until it stands still, the rest is the gust
        private _last = [1e6, 0, 0];
        waitUntil {
            uiSleep 0.3;
            private _isStill = wind vectorDistance _last < 0.01;
            _last = wind;
            _isStill || { diag_tickTime > _end }
        };
        _isThere = wind vectorDistance _wanted < 0.3;
        if ( !_isThere ) then { autotest_blowingGust = wind vectorDiff _set };
    };
    _isThere
};

// the wind and ACE as before the first blowingWind
autotest_helper_fnc_blowingWindBack = {
    autotest_blowingWindBefore params ["_wind", "_isAcePaused"];
    setWind [_wind select 0, _wind select 1, true];
    ace_weather_disableWindSimulation = _isAcePaused;
    autotest_blowingWindBefore = nil;
    autotest_blowingGust = nil;
};

// what the server asks for, for one preset at an intensity
autotest_helper_fnc_blowingRequest = {
    params ["_targets", "_name", "_intensity", ["_visibility", 20000]];
    private _values = [_name] call storm_fx_blowing_fnc_getValues;
    storm_fx_blowing_slots = createHashMapFromArray [["autotest", [_name, _values, _intensity]]];
    private _request = [_targets, _values get "effect", _visibility] call storm_fx_blowing_fnc_getRequest;
    storm_fx_blowing_slots = nil;
    _request
};

// What is wrong with spots, measured here on purpose and not with the function of the mod: [what, value] for each
autotest_helper_fnc_blowingWrong = {
    params ["_found", "_wind", "_center", "_radius"];
    private _wrong = [];
    {
        _x params ["_place", "_data"];
        _data params ["_spot"];
        _spot params ["_start", "", "_rise", "_normal", "_seconds"];
        private _ground = (getTerrainHeightASL _start) max 0;
        private _height = (_start select 2) - _ground;

        if ( _place distance2D _center > _radius + 0.1 ) then { _wrong pushBack ["too far away", _place distance2D _center] };
        if ( (_start vectorAdd (_wind vectorMultiply 2)) distance2D _place > 0.1 ) then { _wrong pushBack ["doesn't start upwind", _start] };
        if ( _height < 0.05 || { _height > 0.2 } ) then { _wrong pushBack ["height", _height] };
        if ( _seconds < LIFE_MIN || { _seconds > LIFE_MAX + 0.01 } ) then { _wrong pushBack ["seconds", _seconds] };
        if ( _rise > RISE_MAX || { _rise < - FALL_MAX } ) then { _wrong pushBack ["steep", _rise] };
        if ( abs (vectorMagnitude _normal - 1) > 0.01 ) then { _wrong pushBack ["upright vector", _normal] };

        // the ground along the way, at 8 points for the longest life
        private _speed = vectorMagnitude _wind;
        for "_i" from 1 to 8 do {
            private _time = LIFE_MAX * _i / 8;
            if ( _time > _seconds + 0.01 ) exitWith {};
            private _off = ((getTerrainHeightASL (_start vectorAdd (_wind vectorMultiply _time))) max 0) - _ground - _rise * _speed * _time;
            if ( abs _off > BUMP + 0.02 ) exitWith { _wrong pushBack ["not even", _off] };
        };

        if ( lineIntersectsSurfaces [_start, _start vectorAdd [0, 0, 20]] isNotEqualTo [] ) then { _wrong pushBack ["roof", _start] };
        private _from = _start vectorAdd [0, 0, 0.5];
        // a bit less: the way ends at the wall
        private _to = _from vectorAdd (_wind vectorMultiply (_seconds * 0.95)) vectorAdd [0, 0, _rise * _speed * _seconds * 0.95];
        if ( lineIntersectsSurfaces [_from, _to] isNotEqualTo [] ) then { _wrong pushBack ["wall", _start] };
    } forEach _found;
    _wrong
};

// the same for a plume. Its height depends on the kind: [lowest, highest, metres around the centre]
autotest_helper_fnc_plumesWrong = {
    params ["_found", "_wind", "_center", "_radius"];
    private _limits = createHashMapFromArray [["normal", [1.5, 3.5, 28]], ["dark", [1.5, 3.5, 28]], ["high", [4, 11, 35]]];
    private _wrong = [];
    {
        _x params ["_place", "_data"];
        _data params ["_spot"];
        _spot params ["_start", "_name", "_kind"];
        (_limits getOrDefault [_kind, [0, -1, 0]]) params ["_low", "_high", "_far"];
        private _height = (_start select 2) - ((getTerrainHeightASL _start) max 0);

        if ( count _spot isNotEqualTo 3 || { _name isNotEqualTo SAND_PLUMES } ) then { _wrong pushBack ["spot", _spot] };
        if ( _place distance2D _center > (_radius min _far) + 0.1 ) then { _wrong pushBack ["too far away", _kind, _place distance2D _center] };
        if ( (_start vectorAdd (_wind vectorMultiply 2)) distance2D _place > 0.1 ) then { _wrong pushBack ["doesn't start upwind", _start] };
        if ( _height < _low - 0.05 || { _height > _high + 0.05 } ) then { _wrong pushBack ["height", _kind, _height] };
        if ( lineIntersectsSurfaces [_start, _start vectorAdd [0, 0, 20]] isNotEqualTo [] ) then { _wrong pushBack ["roof", _start] };
        if ( lineIntersectsSurfaces [_start, _start vectorAdd (_wind vectorMultiply FREE_TIME)] isNotEqualTo [] ) then { _wrong pushBack ["wall", _start] };
    } forEach _found;
    _wrong
};

// neither streamers nor plumes
autotest_helper_fnc_checkNoStreamers = {
    {
        [_x + ": no loop on the server", [{ !(_this in storm_core_placement_server) }, 5, _x] call autotest_fnc_waitFor] call autotest_fnc_check;
        [_x + ": no loop on the client", [{ !(_this in storm_core_placement_client) }, 3, _x] call autotest_fnc_waitFor] call autotest_fnc_check;
        [_x + ": nothing for late joiners", ([_x] call autotest_helper_fnc_placementAnswer) select 1, []] call autotest_fnc_checkEqual;
    } forEach ["streamers", "plumes"];
    private _variables = allVariables missionNamespace select {
        (_x select [0, 17]) == "storm_fx_blowing_" && { !("_fnc_" in toLowerANSI _x) } && { !isNil { missionNamespace getVariable _x } }
    };
    _variables = _variables apply { toLowerANSI _x };
    ["only the setting is left", _variables, ["storm_fx_blowing_set_background"]] call autotest_fnc_checkEqual;
    ["no particle source left", [{ allMissionObjects "#particlesource" isEqualTo [] }, 2] call autotest_fnc_waitFor, allMissionObjects "#particlesource"] call autotest_fnc_check;
};

[
    ["Presets", {
        private _names = "getText (_x >> 'effect') == 'blowing' && { getNumber (_x >> 'scope') == 2 }" configClasses (configFile >> "CfgStorm_EffectPresets");
        _names = _names apply { configName _x };
        _names sort true;
        ["all presets", _names, [SAND, SNOW]] call autotest_fnc_checkEqual;

        {
            private _values = [_x] call storm_fx_blowing_fnc_getValues;
            private _numbers = ["spots", "interval", "radius", "windtime", "height", "placeheight", "bursttime", "pausetime", "lifemin", "lifemax", "signalmin", "signalmax"];
            [_x + ": all numbers are numbers", _numbers select { !((_values getOrDefault [_x, ""]) isEqualType 0) }, []] call autotest_fnc_checkEqual;
            [_x + ": follows the wind", _values get "signal", "wind"] call autotest_fnc_checkEqual;
            [_x + ": 12 spots for 8 to 16 s", ["spots", "lifemin", "lifemax"] apply { _values get _x }, [12, 8, 16]] call autotest_fnc_checkEqual;

            private _day = configFile >> "CfgCloudlets" >> _values get "cloudlet";
            private _night = configFile >> "CfgCloudlets" >> _values get "cloudletnight";
            [_x + ": the cloudlets exist", isClass _day && { isClass _night }] call autotest_fnc_check;
            [_x + ": flat models", [_day, _night] apply { getText (_x >> "particleType") }, ["SpaceObject", "SpaceObject"]] call autotest_fnc_checkEqual;
            [_x + ": lives as long as the tests say", getNumber (_day >> "lifeTime") + getNumber (_day >> "lifeTimeVar"), LIFE_MAX] call autotest_fnc_checkEqual;
            private _shapes = getArray (_day >> "storm_fx_blowing_shapes") + getArray (_night >> "storm_fx_blowing_shapes");
            [_x + ": 4 models for the day and 4 others for the night", count (_shapes arrayIntersect _shapes), 8] call autotest_fnc_checkEqual;
            [_x + ": every model exists", _shapes select { !fileExists (_x trim ["\", 1]) }, []] call autotest_fnc_checkEqual;
        } forEach _names;

        storm_core_classCache set ["cfgstorm_effectpresets/autotest_other", createHashMapFromArray [["classname", "autotest_other"], ["scope", 2], ["effect", "sound"]]];
        ["a preset of another effect is rejected", count (["autotest_other"] call storm_fx_blowing_fnc_getValues), 0] call autotest_fnc_checkEqual;
        storm_core_classCache set ["cfgstorm_effectpresets/autotest_round", createHashMapFromArray [["classname", "autotest_round"], ["scope", 2], ["effect", "blowing"], ["cloudlet", "storm_presets_Snow"]]];
        ["particles without models for streaks are rejected", count (["autotest_round"] call storm_fx_blowing_fnc_getValues), 0] call autotest_fnc_checkEqual;
    }],

    ["What is wanted", {
        private _fnc_request = {
            params ["_sand", "_snow", ["_visibility", 20000]];
            storm_fx_blowing_slots = createHashMapFromArray [
                ["autotest_a", [SAND, [SAND] call storm_fx_blowing_fnc_getValues, _sand]],
                ["autotest_b", [SNOW, [SNOW] call storm_fx_blowing_fnc_getValues, _snow]]
            ];
            private _request = [[player], "blowing", _visibility] call storm_fx_blowing_fnc_getRequest;
            ["preset", "count", "radius", "groupRadius"] apply { _request getOrDefault [_x, -1] }
        };
        ["the stronger preset counts: sand", [1, 0.5] call _fnc_request, [SAND, 12, 20, 10]] call autotest_fnc_checkEqual;
        ["the stronger preset counts: snow", [0.2, 0.5] call _fnc_request, [SNOW, 6, 20, 10]] call autotest_fnc_checkEqual;
        ["dense fog: closer, and fewer", [1, 0, 13] call _fnc_request, [SAND, 9, 15, 7.5]] call autotest_fnc_checkEqual;
        ["none at intensity 0", [0, 0] call _fnc_request, [-1, -1, -1, -1]] call autotest_fnc_checkEqual;
        storm_fx_blowing_slots = nil;
        ["none without a storm", count ([[player], "blowing"] call storm_fx_blowing_fnc_getRequest), 0] call autotest_fnc_checkEqual;

        // the background setting, sand blows from 5 to 14 m/s
        storm_fx_blowing_set_background = SAND;
        private _fnc_background = {
            params ["_speed", "_effect"];
            [_speed] call autotest_helper_fnc_windSignal;
            private _request = [[player], _effect, 20000] call storm_fx_blowing_fnc_getRequest;
            ["preset", "count"] apply { _request getOrDefault [_x, -1] }
        };
        ["background: none in light wind", [5, "blowing"] call _fnc_background, [-1, -1]] call autotest_fnc_checkEqual;
        ["background: half of them in more wind", [9.5, "blowing"] call _fnc_background, [SAND, 6]] call autotest_fnc_checkEqual;
        ["background: all of them in strong wind", [20, "blowing"] call _fnc_background, [SAND, 12]] call autotest_fnc_checkEqual;
        ["background: no plumes", [20, "plumes"] call _fnc_background, [-1, -1]] call autotest_fnc_checkEqual;
        [9.5] call autotest_helper_fnc_windSignal;
        ["a stronger storm counts", [0, 1] call _fnc_request, [SNOW, 12, 20, 10]] call autotest_fnc_checkEqual;
        ["a weaker one doesn't", [0, 0.2] call _fnc_request, [SAND, 6, 20, 10]] call autotest_fnc_checkEqual;
        storm_fx_blowing_slots = nil;
        storm_fx_blowing_set_background = "";
        [] call autotest_helper_fnc_windSignal;
    }],

    ["Streamers without a storm", {
        // the setting itself starts and ends the loop
        [20] call autotest_helper_fnc_windSignal;
        ["storm_fx_blowing_set_background", SNOW, 0, "server"] call CBA_settings_fnc_set;
        if ( storm_fx_blowing_set_background isNotEqualTo SNOW ) exitWith {
            [] call autotest_helper_fnc_windSignal;
            ["the setting is forced on this PC"] call autotest_fnc_skip
        };
        ["12 spots", [{ count call autotest_helper_fnc_blowingActive isEqualTo 12 }, 20] call autotest_fnc_waitFor, count call autotest_helper_fnc_blowingActive] call autotest_fnc_check;
        ["some of them blow", [{ count call autotest_helper_fnc_blowingShown > 0 }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
        [0] call autotest_helper_fnc_windSignal;
        ["the wind drops: none", [{ call autotest_helper_fnc_blowingActive isEqualTo [] }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["but the server goes on looking", "streamers" in storm_core_placement_server] call autotest_fnc_check;
        ["storm_fx_blowing_set_background", "", 0, "server"] call CBA_settings_fnc_set;
        [] call autotest_helper_fnc_windSignal;
        call autotest_helper_fnc_checkNoStreamers;
    }, 60],

    ["Spots on flat ground, on slopes and next to a house", {
        // in one go: the wind must not change between the two
        private _fnc_find = {
            params ["_center", "_radius", "_count"];
            private _result = [];
            isNil {
                private _request = [[player], SAND, 1] call autotest_helper_fnc_blowingRequest;
                _result = [[_center, _radius, _count, _request] call storm_fx_blowing_fnc_findPlaces, wind];
            };
            _result
        };

        ["condition: wind from the west", [10, 90] call autotest_helper_fnc_blowingWind, wind] call autotest_fnc_check;
        ([autotest_base, 20, 18] call _fnc_find) params ["_flat", "_wind"];
        ["next to the runway: nearly every search finds a spot, not more than asked for", count _flat > 14 && { count _flat <= 18 }, count _flat] call autotest_fnc_check;
        ["never more than 30 tries in a call", count ([autotest_base, 20, 100] call _fnc_find select 0) <= 30] call autotest_fnc_check;
        ["next to the runway: all of them are fine", [_flat, _wind, autotest_base, 20] call autotest_helper_fnc_blowingWrong, []] call autotest_fnc_checkEqual;
        ["next to the runway: hardly any rise", _flat select { abs (_x select 1 select 0 select 2) > 0.05 }, []] call autotest_fnc_checkEqual;
        ["the spots have the preset and the direction of the wind", _flat select { (_x select 1 select 0 select 1) isNotEqualTo SAND || { abs ((_x select 1 select 1) - 90) > 3 } }, []] call autotest_fnc_checkEqual;

        // slopes of 5 to 20 %, wherever they are on the terrain
        private _slopes = [];
        for "_i" from 1 to 3000 do {
            private _position = autotest_base getPos [300 + random 6000, random 360];
            if ( surfaceIsWater _position ) then { continue };
            private _up = (surfaceNormal _position) select 2;
            if ( _up > 0.98 && { _up < 0.9987 } ) then { _slopes pushBack [_position select 0, _position select 1, 0] };
            if ( count _slopes >= 30 ) exitWith {};
        };
        private _found = [];
        private _wrong = [];
        {
            ([_x, 20, 10] call _fnc_find) params ["_spots", "_wind"];
            _found append _spots;
            _wrong append ([_spots, _wind, _x, 20] call autotest_helper_fnc_blowingWrong);
        } forEach _slopes;
        ["slopes are found", count _slopes, 30] call autotest_fnc_checkEqual;
        ["slopes: spots are found", count _found > 50, count _found] call autotest_fnc_check;
        ["slopes: all of them are fine", _wrong, []] call autotest_fnc_checkEqual;
        private _rises = _found apply { _x select 1 select 0 select 2 };
        ["slopes: some go up, some go down", selectMax _rises > 0.02 && { selectMin _rises < -0.02 }, [selectMin _rises, selectMax _rises]] call autotest_fnc_check;

        private _place = autotest_base vectorAdd [0, 40, 0];
        private _house = createVehicle ["Land_i_House_Small_01_V1_F", _place, [], 0, "CAN_COLLIDE"];
        uiSleep 1;
        {
            _x params ["_what", "_offset"];
            private _center = _place vectorAdd _offset;
            private _count = 0;
            private _wrong = [];
            // a call has only 30 tries
            for "_i" from 1 to 5 do {
                ([_center, 12, 100] call _fnc_find) params ["_near", "_wind"];
                _count = _count + count _near;
                _wrong append ([_near, _wind, _center, 12] call autotest_helper_fnc_blowingWrong);
            };
            [format ["house: spots %1 are found", _what], _count > 10, _count] call autotest_fnc_check;
            [format ["house: spots %1: none under its roof, and none blows through it", _what], _wrong, []] call autotest_fnc_checkEqual;
        } forEach [
            // the way starts 2 s of wind before the place
            ["that start at it", [20, 0, 0]],
            ["that blow towards it", [0, 0, 0]]
        ];

        // what a call costs where nothing is free: the way starts on open ground, and the wall is 8 m downwind. So every try needs both lines
        private _runs = 50;
        private _blocked = [];
        private _time = 0;
        isNil {
            private _request = [[player], SAND, 1] call autotest_helper_fnc_blowingRequest;
            _request set ["windTime", 0];
            private _start = diag_tickTime;
            for "_i" from 1 to _runs do { _blocked append ([_place vectorAdd [-8, 0, 0], 1, 18, _request] call storm_fx_blowing_fnc_findPlaces) };
            _time = (diag_tickTime - _start) * 1000 / _runs;
        };
        ["in front of a wall: no spot", _blocked, []] call autotest_fnc_checkEqual;
        [format ["a search without any free spot takes %1 ms", _time toFixed 2]] call autotest_fnc_log;
        deleteVehicle _house;

        ["none for someone in an aircraft", ([autotest_base vectorAdd [0, 0, 150], 20, 10] call _fnc_find) select 0, []] call autotest_fnc_checkEqual;
        call autotest_helper_fnc_blowingWindBack;
    }, 120],

    ["Number of spots, and the wind turns", {
        ["condition: wind from the west", [10, 90] call autotest_helper_fnc_blowingWind, wind] call autotest_fnc_check;

        // what the server does in a tick
        private _fnc_pick = {
            params ["_targets", "_intensity", "_active", ["_time", 100], ["_definition", storm_core_placement_types get "streamers"]];
            private _result = [];
            isNil {
                private _request = [_targets, SAND, _intensity] call autotest_helper_fnc_blowingRequest;
                _result = [_targets, _request, _active, _definition, _time] call storm_core_placement_fnc_selectPlaces;
            };
            _result
        };
        private _fnc_fill = {
            params ["_targets"];
            private _active = [];
            for "_i" from 1 to 8 do { _active = [_targets, 1, _active] call _fnc_pick };
            _active
        };

        private _first = [[player], 1, []] call _fnc_pick;
        ["6 in the first run", count _first, 6] call autotest_fnc_checkEqual;
        private _full = [[player]] call _fnc_fill;
        ["a lone player gets 12, and not more", count _full, 12] call autotest_fnc_checkEqual;
        ["each stays for 8 to 16 s", _full select { (_x select 2) < 108 || { (_x select 2) > 116 } }, []] call autotest_fnc_checkEqual;
        ["they stay the next time", [[player], 1, _full, 104] call _fnc_pick, _full] call autotest_fnc_checkEqual;
        ["half the intensity, half of them", count ([[player], 0.5, _full, 104] call _fnc_pick), 6] call autotest_fnc_checkEqual;

        private _fnc_unit = {
            private _unit = createGroup civilian createUnit ["C_man_1", autotest_base vectorAdd _this, [], 0, "CAN_COLLIDE"];
            _unit disableAI "all";
            _unit setPosATL ((getPosATL player) vectorAdd _this);
            _unit
        };
        private _next = [5, 0, 0] call _fnc_unit;
        private _close = [14, 0, 0] call _fnc_unit;
        private _far = [0, -70, 0] call _fnc_unit;
        ["two next to each other share them", count ([[player, _next]] call _fnc_fill), 12] call autotest_fnc_checkEqual;
        private _both = count ([[player, _close]] call _fnc_fill);
        ["two groups close together don't add up", _both >= 12 && { _both < 24 }, _both] call autotest_fnc_check;
        ["two groups far apart have their own", count ([[player, _far]] call _fnc_fill), 24] call autotest_fnc_checkEqual;
        { deleteVehicle _x } forEach [_next, _close, _far];

        // metres east of a unit for each of its spots
        private _fnc_east = {
            params ["_unit", "_spots"];
            private _unitX = (getPosASL _unit) select 0;
            _spots apply { (_x select 0 select 0) - _unitX }
        };
        private _around = [player, _full] call _fnc_east;
        ["someone who stands has them all around", selectMin _around < 0 && { selectMax _around > 0 }, _around] call autotest_fnc_check;

        // an AI drives away to the east
        private _driver = [45, 0, 0] call _fnc_unit;
        private _car = createVehicle ["C_Offroad_01_F", (getPosATL player) vectorAdd [40, 0, 0], [], 0, "CAN_COLLIDE"];
        _car setDir 90;
        _driver moveInDriver _car;
        [{ _this setVelocity [10, 0, 0]; (velocity _this select 0) > 7 }, 5, _car] call autotest_fnc_waitFor;
        private _speed = 0;
        private _ahead = [];
        isNil {
            _speed = (velocity vehicle _driver) select 0;
            _ahead = [_driver, [[_driver]] call _fnc_fill] call _fnc_east;
        };
        ["condition: the car drives", _speed > 5, _speed] call autotest_fnc_check;
        // 2.5 s ahead, and 20 m around that
        ["someone who drives has them ahead", count _ahead isEqualTo 12 && { { _x > 0 } count _ahead >= 9 }, _ahead] call autotest_fnc_check;
        ["within the radius around the place after 2.5 s", _ahead select { abs (_x - 2.5 * _speed) > 20.5 }, []] call autotest_fnc_checkEqual;
        _car deleteVehicleCrew _driver;
        deleteVehicle _car;

        // the same, without new ones
        private _without = +(storm_core_placement_types get "streamers");
        _without set ["findPlaces", { [] }];
        ["condition: the wind turns by 10 degrees", [10, 100] call autotest_helper_fnc_blowingWind, wind] call autotest_fnc_check;
        ["10 degrees: they stay", count ([[player], 1, _full, 104, _without] call _fnc_pick), 12] call autotest_fnc_checkEqual;
        ["condition: the wind turns by 30 degrees", [10, 120] call autotest_helper_fnc_blowingWind, wind] call autotest_fnc_check;
        ["30 degrees: all are dropped", [[player], 1, _full, 104, _without] call _fnc_pick, []] call autotest_fnc_checkEqual;

        private _isValid = storm_core_placement_types get "streamers" get "isValid";
        ["condition: wind to the north", [10, 5] call autotest_helper_fnc_blowingWind, wind] call autotest_fnc_check;
        ["across north: 10 and 30 degrees", [355, 335] apply { [[0, 0, 0], [[], _x]] call _isValid }, [true, false]] call autotest_fnc_checkEqual;
        call autotest_helper_fnc_blowingWindBack;
    }, 60],

    ["Bursts follow the clock", {
        private _place = getPosASL player;
        private _fnc_spot = { [_place vectorAdd _this, SAND, 0, [0, 0, 1], 5] };
        private _spot = [3, 4, 0.1] call _fnc_spot;

        // 10 periods of 6.5 s
        private _bursts = [];
        for "_i" from 0 to 649 do { _bursts pushBack ([_spot, 1000 + _i / 10] call storm_fx_blowing_fnc_getBurst) };
        private _blowing = { _x >= 0 } count _bursts;
        ["2.5 of 6.5 seconds", abs (_blowing / 650 - 2.5 / 6.5) < 0.02, _blowing / 650] call autotest_fnc_check;
        private _numbers = (_bursts arrayIntersect _bursts) - [-1];
        _numbers sort true;
        private _first = _numbers select 0;
        ["every burst has the next number", _numbers, _numbers apply { _first + (_numbers find _x) }] call autotest_fnc_checkEqual;
        ["10 or 11 bursts in 65 seconds", count _numbers in [10, 11], count _numbers] call autotest_fnc_check;
        ["the same answer at the same time", [_spot, 1234.5] call storm_fx_blowing_fnc_getBurst, [+_spot, 1234.5] call storm_fx_blowing_fnc_getBurst] call autotest_fnc_checkEqual;

        // on the client: three spots next to the player, 2 s apart in time, and one far away
        private _list = [[0, 10, 0.1], [2, 10, 0.1], [4, 10, 0.1], [300, 0, 0.1]] apply { _x call _fnc_spot };
        private _keys = _list apply { [_x select 0] call storm_core_placement_fnc_getKey };
        isNil { ["streamers", _list] call storm_core_placement_fnc_receiveList };
        private _samples = 0;
        private _late = 0;
        private _seen = [];
        private _models = [];
        private _wrong = [];
        private _end = diag_tickTime + 14;
        while { diag_tickTime < _end } do {
            isNil {
                private _shown = call autotest_helper_fnc_blowingShown;
                {
                    private _isShown = (_keys select _forEachIndex) in _shown;
                    if ( _isShown ) then {
                        _seen pushBackUnique _forEachIndex;
                        private _data = (_shown get (_keys select _forEachIndex)) select 1;
                        _models pushBackUnique (_data select 2);
                        if ( (getPosASL (_data select 0)) distance (_x select 0) > 0.5 ) then { _wrong pushBackUnique _forEachIndex };
                    };
                    if ( _forEachIndex < 3 ) then {
                        _samples = _samples + 1;
                        if ( _isShown isNotEqualTo (([_x] call storm_fx_blowing_fnc_getBurst) >= 0) ) then { _late = _late + 1 };
                    };
                } forEach _list;
            };
            uiSleep 0.05;
        };
        _seen sort true;
        ["every spot near the camera had a burst, the far one none", _seen, [0, 1, 2]] call autotest_fnc_checkEqual;
        // a client looks every 0.2 s, and each period has a start and an end
        ["the sources come and go with the clock", _late / _samples < 0.12, _late / _samples] call autotest_fnc_check;
        ["the sources are at their spots", _wrong, []] call autotest_fnc_checkEqual;
        ["streaks take several models", count _models > 1 && { !(-1 in _models) }, _models] call autotest_fnc_check;

        isNil { ["streamers", []] call storm_core_placement_fnc_receiveList };
        call autotest_helper_fnc_checkNoStreamers;
    }, 60],

    ["A burst has one axis", {
        // the way of a burst without its source: [direction, velocity, upright vector, seconds]
        private _fnc_way = {
            params ["_rise"];
            private _data = [[getPosASL player, SAND, _rise, [0, 0, 1], 5]] call storm_fx_blowing_fnc_startBurst;
            deleteVehicle (_data select 0);
            _data select 3
        };
        private _fnc_level = { [_this select 0, _this select 1, 0] };
        // degrees between two vectors. The cosine can be a bit more than 1
        private _fnc_angle = { params ["_a", "_b"]; acos (((_a vectorCos _b) min 1) max -1) };

        ["condition: wind from the west", [10, 90] call autotest_helper_fnc_blowingWind, wind] call autotest_fnc_check;
        private _ways = [];
        private _wind = [0, 0, 0];
        isNil {
            _wind = wind call _fnc_level;
            for "_i" from 1 to 40 do { _ways pushBack ([0] call _fnc_way) };
        };
        private _angles = _ways apply { [_x select 0, _wind] call _fnc_angle };
        ["at most 4 degrees from the wind", selectMax _angles < 4.2, selectMax _angles] call autotest_fnc_check;
        ["not all of them the same", selectMax _angles - selectMin _angles > 1, [selectMin _angles, selectMax _angles]] call autotest_fnc_check;
        ["as fast as the wind", _ways select { abs (vectorMagnitude (_x select 1) - vectorMagnitude _wind) > 0.05 }, []] call autotest_fnc_checkEqual;

        // uphill and downhill
        {
            private _rise = _x;
            private _way = [];
            isNil { _wind = wind call _fnc_level; _way = [_rise] call _fnc_way };
            _way params ["_direction", "_velocity"];
            [format ["rise %1: flies the way it points", _rise], [_direction, _velocity] call _fnc_angle < 0.1, _way] call autotest_fnc_check;
            [format ["rise %1: climbs with the ground", _rise], abs ((_velocity select 2) - _rise * vectorMagnitude _wind) < 0.05, _velocity] call autotest_fnc_check;
        } forEach [0.1, -0.2];

        // the wind turns while bursts blow
        private _list = [0, 1, 2, 3, 4, 5] apply { [getPosASL player vectorAdd [_x, 10, 0.1], SAND, 0, [0, 0, 1], 5] };
        isNil { ["streamers", _list] call storm_core_placement_fnc_receiveList };
        ["condition: a burst blows", [{ count call autotest_helper_fnc_blowingShown > 0 }, 8] call autotest_fnc_waitFor] call autotest_fnc_check;
        // the way of every burst when it is seen for the first time, and the wind of that moment. They start one after the other
        private _first = createHashMap;
        private _changed = [];
        private _compared = 0;
        private _start = diag_tickTime;
        private _isTurned = false;
        while { diag_tickTime < _start + 5 } do {
            if ( !_isTurned && { diag_tickTime > _start + 2 } ) then { setWind [0, -10, true]; _isTurned = true };
            isNil {
                {
                    private _key = [_x, _y select 0];
                    private _way = _y select 1 select 3;
                    if !( _key in _first ) then { _first set [_key, [+_way, wind]]; continue };
                    (_first get _key) params ["_wayBefore", "_windThen"];
                    if ( _way isNotEqualTo _wayBefore ) then { _changed pushBackUnique _key };
                    if ( [_windThen, wind] call _fnc_angle > 45 ) then { _compared = _compared + 1 };
                } forEach (call autotest_helper_fnc_blowingShown);
            };
            uiSleep 0.05;
        };
        ["a burst keeps its axis when the wind turns", _compared > 0 && { _changed isEqualTo [] }, [_compared, _changed]] call autotest_fnc_check;
        isNil { ["streamers", []] call storm_core_placement_fnc_receiveList };

        // hardly any wind, and none
        {
            [format ["condition: wind of %1 m/s", _x], [_x, 90] call autotest_helper_fnc_blowingWind, wind] call autotest_fnc_check;
            private _way = [0] call _fnc_way;
            _way params ["_direction", "_velocity"];
            [format ["wind of %1 m/s: there is a direction", _x], abs (vectorMagnitude _direction - 1) < 0.01 && { (_direction + _velocity) findIf { !finite _x } < 0 }, [wind, _way]] call autotest_fnc_check;
            [format ["wind of %1 m/s: the streaks hardly move", _x], vectorMagnitude _velocity < 0.4, _velocity] call autotest_fnc_check;
        } forEach [0.1, 0];

        call autotest_helper_fnc_blowingWindBack;
        call autotest_helper_fnc_checkNoStreamers;
    }, 60],

    ["The wind doesn't move a streak in flight", {
        // One particle with the values of the class, and a script that tells where it is. The wind turns by 90 degrees while it flies
        private _config = configFile >> "CfgCloudlets" >> SAND;
        private _fnc_fly = {
            params ["_rubbing"];
            [10, 90] call autotest_helper_fnc_blowingWind;
            private _start = getPosASL player vectorAdd [0, 5, 2];
            // read once: the wind still moves a little, and the direction has to be the one of the velocity
            private _velocity = +wind;
            _velocity set [2, 0];
            private _direction = vectorNormalized _velocity;
            autotest_particles = [];
            drop [
                [getText (_config >> "particleShape"), 1, 0, 1, 0], "", "SpaceObject",
                0.5, 6, ASLToAGL _start, _velocity,
                0, getNumber (_config >> "weight"), getNumber (_config >> "volume"), _rubbing,
                [1], [[1, 1, 1, 1]], [1], 0, 0,
                "helpers\particle.sqf", "helpers\particle.sqf", "", 0, false, -1, [[0, 0, 0, 0]],
                [_direction, [0, 0, 1]]
            ];
            uiSleep 1;
            private _isTurned = [10, 180] call autotest_helper_fnc_blowingWind;
            uiSleep 6;
            // metres along the axis, metres away from it, metres up
            private _flight = autotest_particles apply {
                private _way = (AGLToASL _x) vectorDiff _start;
                private _along = [_way select 0, _way select 1, 0] vectorDotProduct _direction;
                [_along, vectorMagnitude ([_way select 0, _way select 1, 0] vectorDiff (_direction vectorMultiply _along)), _way select 2]
            };
            autotest_particles = nil;
            [format ["rubbing %1, wind %2 m/s: [along, aside, up] every 0.5 s: %3", _rubbing, vectorMagnitude _velocity, _flight]] call autotest_fnc_log;
            [_flight, _isTurned, vectorMagnitude _velocity]
        };

        ["rubbing of the class", getNumber (_config >> "rubbing"), 0] call autotest_fnc_checkEqual;
        ([0] call _fnc_fly) params ["_flight", "_isTurned", "_speed"];
        ["condition: the wind has turned", _isTurned] call autotest_fnc_check;
        ["condition: the particle tells where it is", count _flight > 8, count _flight] call autotest_fnc_check;
        private _aside = selectMax ([0] + (_flight apply { _x select 1 }));
        ["it stays on its axis", _aside < 0.2, _aside] call autotest_fnc_check;
        private _along = selectMax ([0] + (_flight apply { _x select 0 }));
        ["it keeps its speed for 6 s", abs (_along / (6 * _speed) - 1) < 0.1, _along / (6 * _speed)] call autotest_fnc_check;
        // a streak is only 0.1 m above the ground
        private _up = selectMax ([0] + (_flight apply { abs (_x select 2) }));
        ["it keeps its height", _up < 0.1, _up] call autotest_fnc_check;

        // the same with rubbing, or the test above would say nothing
        ([5] call _fnc_fly) params ["_flightBefore"];
        private _asideBefore = selectMax ([0] + (_flightBefore apply { _x select 1 }));
        ["condition: with rubbing the wind takes it along", _asideBefore > 5, _asideBefore] call autotest_fnc_check;

        call autotest_helper_fnc_blowingWindBack;
    }, 60],

    ["Particles of the night", {
        private _date = date;
        private _spot = [getPosASL player, SAND, 0, [0, 0, 1], 5];
        private _fnc_class = {
            private _data = [_spot] call storm_fx_blowing_fnc_startBurst;
            deleteVehicle (_data select 0);
            _data select 1
        };
        setDate [2035, 6, 21, 12, 0];
        ["it is day", [{ sunOrMoon > 0.5 }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["class of the day", call _fnc_class, SAND] call autotest_fnc_checkEqual;
        setDate [2035, 6, 21, 0, 0];
        ["it is night", [{ sunOrMoon < 0.5 }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["class of the night", call _fnc_class, SAND + "_Night"] call autotest_fnc_checkEqual;
        setDate _date;
    }],

    ["Through a storm", {
        // where they blow is random. This checks the chain and the cleanup
        storm_core_classCache set ["cfgstorms/autotest_blowing", createHashMapFromArray [
            ["classname", "autotest_blowing"], ["scope", 2], ["displayname", ""],
            ["blowing", [SNOW]]
        ]];
        [20] call autotest_helper_fnc_windSignal;
        ["autotest_blowing", 0, 1] call storm_core_fnc_request;
        ["12 spots", [{ count call autotest_helper_fnc_blowingActive isEqualTo 12 }, 20] call autotest_fnc_waitFor, count call autotest_helper_fnc_blowingActive] call autotest_fnc_check;
        ["late joiners get the list", (["streamers"] call autotest_helper_fnc_placementAnswer) select 1 isNotEqualTo []] call autotest_fnc_check;
        ["all near the player", (call autotest_helper_fnc_blowingActive) select { (_x select 0) distance2D player > 21 }, []] call autotest_fnc_checkEqual;
        private _lists = [];
        isNil {
            _lists = [
                (storm_core_placement_client getOrDefault ["streamers", createHashMap]) getOrDefault ["list", []],
                (call autotest_helper_fnc_blowingActive) apply { _x select 1 select 0 }
            ];
        };
        // not in the same order: a new spot goes to the end of the list that is sent
        _lists = _lists apply { private _texts = _x apply { str _x }; _texts sort true; _texts };
        ["the client has the spots, without what only the server needs", _lists select 0, _lists select 1] call autotest_fnc_checkEqual;
        private _most = 0;
        private _end = diag_tickTime + 15;
        while { diag_tickTime < _end } do {
            _most = _most max count (call autotest_helper_fnc_blowingShown);
            uiSleep 0.2;
        };
        ["some blow, but never all", _most > 0 && { _most < 12 }, _most] call autotest_fnc_check;
        ["still 12", count call autotest_helper_fnc_blowingActive in [11, 12], count call autotest_helper_fnc_blowingActive] call autotest_fnc_check;
        [0] call autotest_helper_fnc_windSignal;
        ["the wind drops: none, although the storm goes on", [{ call autotest_helper_fnc_blowingActive isEqualTo [] }, 5] call autotest_fnc_waitFor, count call autotest_helper_fnc_blowingActive] call autotest_fnc_check;
        [] call autotest_helper_fnc_windSignal;

        [0] call storm_core_fnc_stop;
        [10] call autotest_helper_fnc_checkClean;
        call autotest_helper_fnc_checkNoStreamers;
    }, 90],

    ["Plumes: presets and kinds of cloud", {
        private _names = "getText (_x >> 'effect') == 'plumes' && { getNumber (_x >> 'scope') == 2 }" configClasses (configFile >> "CfgStorm_EffectPresets");
        _names = _names apply { configName _x };
        _names sort true;
        ["all presets", _names, [SAND_PLUMES, SNOW_PLUMES]] call autotest_fnc_checkEqual;

        {
            private _name = _x;
            private _values = [_name] call storm_fx_blowing_fnc_getValues;
            private _numbers = ["spots", "spotinterval", "spotintervalnight", "radius", "windtime", "height", "placeheight", "bursttime", "pausetime", "lifemin", "lifemax", "signalmin", "signalmax"];
            [_name + ": all numbers are numbers", _numbers select { !((_values getOrDefault [_x, ""]) isEqualType 0) }, []] call autotest_fnc_checkEqual;
            [_name + ": follows the wind", _values get "signal", "wind"] call autotest_fnc_checkEqual;

            // the preset itself, and every kind laid over it
            {
                private _what = format ["%1, kind '%2'", _name, _x];
                private _kind = [_name, _x] call storm_fx_blowing_fnc_getValues;
                private _day = configFile >> "CfgCloudlets" >> _kind get "cloudlet";
                private _night = configFile >> "CfgCloudlets" >> _kind get "cloudletnight";
                [_what + ": classes for day and night", isClass _day && { isClass _night }] call autotest_fnc_check;
                [_what + ": the radius is within that of the preset", (_kind get "radius") <= (_values get "radius"), _kind get "radius"] call autotest_fnc_check;
                [_what + ": not below the shortest interval", (_kind get "spotinterval") >= 0.001, _kind get "spotinterval"] call autotest_fnc_check;
            } forEach ([""] + keys (_values get "kinds"));
        } forEach _names;

        private _kinds = ([SAND_PLUMES] call storm_fx_blowing_fnc_getValues) get "kinds";
        ["kinds of the sand with their shares", ["normal", "dark", "high"] apply { (_kinds getOrDefault [_x, createHashMap]) getOrDefault ["share", 0] }, [5, 4, 7]] call autotest_fnc_checkEqual;
        ["the snow has one kind", count (([SNOW_PLUMES] call storm_fx_blowing_fnc_getValues) get "kinds"), 0] call autotest_fnc_checkEqual;
        private _fnc_some = { ["height", "placeheight", "radius", "cloudlet"] apply { _this get _x } };
        ["values of a kind", ([SAND_PLUMES, "high"] call storm_fx_blowing_fnc_getValues) call _fnc_some, [4, 7, 35, SAND_PLUMES + "_High"]] call autotest_fnc_checkEqual;
        ["a kind takes the rest from the preset", ([SAND_PLUMES, "normal"] call storm_fx_blowing_fnc_getValues) call _fnc_some, [1.5, 2, 28, SAND_PLUMES]] call autotest_fnc_checkEqual;
        ["the preset stays as it is", ([SAND_PLUMES] call storm_fx_blowing_fnc_getValues) call _fnc_some, [1.5, 2, 35, SAND_PLUMES]] call autotest_fnc_checkEqual;

        storm_core_classCache set ["cfgstorm_effectpresets/autotest_noclass", createHashMapFromArray [["classname", "autotest_noclass"], ["scope", 2], ["effect", "plumes"], ["cloudlet", SNOW_PLUMES],
            ["kinds", createHashMapFromArray [["wrong", createHashMapFromArray [["cloudlet", "autotest_missing"]]]]]
        ]];
        ["a kind without a class is rejected", count (["autotest_noclass"] call storm_fx_blowing_fnc_getValues), 0] call autotest_fnc_checkEqual;
    }],

    ["Plumes: what is wanted", {
        private _fnc_request = {
            params ["_name", ["_intensity", 1], ["_visibility", 20000]];
            private _request = [[player], _name, _intensity, _visibility] call autotest_helper_fnc_blowingRequest;
            ["preset", "count", "radius", "groupRadius", "leadTime"] apply {
                private _value = _request getOrDefault [_x, -1];
                if ( _value isEqualType 0 ) then { round (_value * 10) / 10 } else { _value }
            }
        };
        ["sand", [SAND_PLUMES] call _fnc_request, [SAND_PLUMES, 16, 35, 17.5, 5]] call autotest_fnc_checkEqual;
        ["snow at half the intensity", [SNOW_PLUMES, 0.5] call _fnc_request, [SNOW_PLUMES, 4, 28, 14, 5]] call autotest_fnc_checkEqual;
        ["dense fog: closer, and fewer", [SAND_PLUMES, 1, 14] call _fnc_request, [SAND_PLUMES, 6.9, 15, 7.5, 5]] call autotest_fnc_checkEqual;
        ["streamers keep their own time ahead", ([SAND] call _fnc_request) select 4, 2.5] call autotest_fnc_checkEqual;

        // one effect without the other
        {
            _x params ["_name", "_other"];
            storm_fx_blowing_slots = createHashMapFromArray [["autotest", [_name, [_name] call storm_fx_blowing_fnc_getValues, 1]]];
            [_name + ": nothing of the other effect", count ([[player], _other, 20000] call storm_fx_blowing_fnc_getRequest), 0] call autotest_fnc_checkEqual;
            private _needed = ["streamers", "plumes"] select { [] call (storm_core_placement_types get _x get "isNeeded") };
            [_name + ": only its own loop", _needed, [["plumes"], ["streamers"]] select (_other isEqualTo "plumes")] call autotest_fnc_checkEqual;
            storm_fx_blowing_slots = nil;
        } forEach [[SAND, "plumes"], [SAND_PLUMES, "blowing"]];
    }],

    ["Plumes: places, and which kind", {
        private _fnc_find = {
            params ["_center", "_radius", "_count"];
            private _result = [];
            isNil {
                private _request = [[player], SAND_PLUMES, 1] call autotest_helper_fnc_blowingRequest;
                _result = [[_center, _radius, _count, _request] call storm_fx_blowing_fnc_findPlaces, wind];
            };
            _result
        };
        ["condition: wind from the west", [10, 90] call autotest_helper_fnc_blowingWind, wind] call autotest_fnc_check;

        private _kinds = [];
        private _wrong = [];
        for "_i" from 1 to 40 do {
            ([autotest_base, 35, 18] call _fnc_find) params ["_found", "_wind"];
            _kinds append (_found apply { _x select 1 select 0 select 2 });
            _wrong append ([_found, _wind, autotest_base, 35] call autotest_helper_fnc_plumesWrong);
        };
        ["next to the runway: nearly every search finds a place", count _kinds > 550, count _kinds] call autotest_fnc_check;
        ["next to the runway: all of them are fine", _wrong, []] call autotest_fnc_checkEqual;
        {
            _x params ["_kind", "_share"];
            private _got = ({ _x isEqualTo _kind } count _kinds) / (count _kinds max 1);
            [format ["share of the kind '%1'", _kind], abs (_got - _share) < 0.09, format ["%1, expected %2", _got, _share]] call autotest_fnc_check;
        } forEach [["normal", 5 / 16], ["dark", 4 / 16], ["high", 7 / 16]];

        private _place = autotest_base vectorAdd [0, 40, 0];
        private _house = createVehicle ["Land_i_House_Small_01_V1_F", _place, [], 0, "CAN_COLLIDE"];
        uiSleep 1;
        {
            _x params ["_what", "_offset"];
            private _center = _place vectorAdd _offset;
            private _count = 0;
            private _wrong = [];
            for "_i" from 1 to 5 do {
                ([_center, 12, 100] call _fnc_find) params ["_near", "_wind"];
                _count = _count + count _near;
                _wrong append ([_near, _wind, _center, 12] call autotest_helper_fnc_plumesWrong);
            };
            [format ["house: places %1 are found", _what], _count > 10, _count] call autotest_fnc_check;
            [format ["house: places %1: none under its roof, and none blows through it", _what], _wrong, []] call autotest_fnc_checkEqual;
        } forEach [["that start at it", [20, 0, 0]], ["that blow towards it", [0, 0, 0]]];
        deleteVehicle _house;

        ["none for someone in an aircraft", ([autotest_base vectorAdd [0, 0, 150], 35, 10] call _fnc_find) select 0, []] call autotest_fnc_checkEqual;
        call autotest_helper_fnc_blowingWindBack;
    }, 90],

    ["Plumes: sources on the client", {
        private _date = date;
        private _place = getPosASL player;
        private _fnc_source = {
            params ["_name", "_kind"];
            private _data = [];
            isNil {
                // the frame rate of the test run must not change the numbers
                storm_core_particle_fpsFactor = 1;
                _data = [[_place, _name, _kind]] call storm_fx_blowing_fnc_startPlume;
            };
            deleteVehicle (_data select 0);
            [_data select 1, round ((_data select 2) * 1e5)]
        };
        private _fnc_all = { [[SAND_PLUMES, "normal"], [SAND_PLUMES, "dark"], [SAND_PLUMES, "high"], [SNOW_PLUMES, ""]] apply { _x call _fnc_source } };

        setDate [2035, 6, 21, 12, 0];
        ["it is day", [{ sunOrMoon > 0.5 }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["class and interval of each kind by day", call _fnc_all, [[SAND_PLUMES, 1700], [SAND_PLUMES + "_Dark", 2720], [SAND_PLUMES + "_High", 1540], [SNOW_PLUMES, 800]]] call autotest_fnc_checkEqual;
        setDate [2035, 6, 21, 0, 0];
        ["it is night", [{ sunOrMoon < 0.5 }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["class and interval of each kind at night", call _fnc_all, [[SAND_PLUMES + "_Night", 1500], [SAND_PLUMES + "_Night", 2400], [SAND_PLUMES + "_Night", 1400], [SNOW_PLUMES + "_Night", 800]]] call autotest_fnc_checkEqual;
        setDate _date;

        // many groups near the camera: 4,000 particles per second are too many, 1,500 are allowed
        private _plumes = [];
        for "_i" from 1 to 4 do { _plumes pushBack ["#particlesource" createVehicleLocal [0, 0, 0], "", 0.001, 0.001] };
        [_plumes] call storm_fx_blowing_fnc_thinPlumes;
        private _rate = 0;
        { _rate = _rate + 1 / (_x select 3) } forEach _plumes;
        ["all of them together stay below the limit", abs (_rate - 1500) < 1, _rate] call autotest_fnc_check;
        ["all get thinner by the same", count ((_plumes apply { _x select 3 }) arrayIntersect (_plumes apply { _x select 3 })), 1] call autotest_fnc_checkEqual;
        private _one = [_plumes select 0];
        [_one] call storm_fx_blowing_fnc_thinPlumes;
        ["a single one has its own number again", _one select 0 select 3, 0.001] call autotest_fnc_checkEqual;
        { deleteVehicle (_x select 0) } forEach _plumes;
    }, 40],

    ["Plumes alone, through a storm", {
        // no other effect: they have to work by themselves, for example in plain fog
        storm_core_classCache set ["cfgstorms/autotest_plumes", createHashMapFromArray [
            ["classname", "autotest_plumes"], ["scope", 2], ["displayname", ""],
            ["plumes", [SAND_PLUMES]]
        ]];
        [20] call autotest_helper_fnc_windSignal;
        ["autotest_plumes", 0, 1] call storm_core_fnc_request;
        ["16 places", [{ count call autotest_helper_fnc_plumesActive isEqualTo 16 }, 20] call autotest_fnc_waitFor, count call autotest_helper_fnc_plumesActive] call autotest_fnc_check;
        ["no streamers", "streamers" in storm_core_placement_server, false] call autotest_fnc_checkEqual;
        ["late joiners get the list", (["plumes"] call autotest_helper_fnc_placementAnswer) select 1 isNotEqualTo []] call autotest_fnc_check;
        ["all near the player", (call autotest_helper_fnc_plumesActive) select { (_x select 0) distance2D player > 36 }, []] call autotest_fnc_checkEqual;
        private _lists = [];
        isNil {
            _lists = [
                (storm_core_placement_client getOrDefault ["plumes", createHashMap]) getOrDefault ["list", []],
                (call autotest_helper_fnc_plumesActive) apply { _x select 1 select 0 }
            ];
        };
        _lists = _lists apply { private _texts = _x apply { str _x }; _texts sort true; _texts };
        ["the client has the places with their kinds", _lists select 0, _lists select 1] call autotest_fnc_checkEqual;

        private _sum = 0;
        private _looks = 0;
        private _wrong = 0;
        private _end = diag_tickTime + 12;
        while { diag_tickTime < _end } do {
            isNil {
                private _shown = call autotest_helper_fnc_plumesShown;
                _sum = _sum + count _shown;
                _looks = _looks + 1;
                _wrong = _wrong + ({ isNull (_x select 1 select 0) } count values _shown);
            };
            uiSleep 0.2;
        };
        // each blows for 3 of 5 seconds, at its own time. For a moment all of them can blow by chance, so the average counts
        private _share = _sum / (16 * (_looks max 1));
        ["on average a part of them blows", _share > 0.3 && { _share < 0.9 }, _share] call autotest_fnc_check;
        ["every one that blows has a source", _wrong, 0] call autotest_fnc_checkEqual;
        [0] call autotest_helper_fnc_windSignal;
        ["the wind drops: none, although the storm goes on", [{ call autotest_helper_fnc_plumesActive isEqualTo [] }, 5] call autotest_fnc_waitFor, count call autotest_helper_fnc_plumesActive] call autotest_fnc_check;
        [] call autotest_helper_fnc_windSignal;

        [0] call storm_core_fnc_stop;
        [10] call autotest_helper_fnc_checkClean;
        call autotest_helper_fnc_checkNoStreamers;
    }, 90]
]
