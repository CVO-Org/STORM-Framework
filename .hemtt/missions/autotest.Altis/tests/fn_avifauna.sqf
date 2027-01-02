/*
* Author: Zorn
* The birds of fx_avifauna: the config and the sounds, who turns them on, how many flocks a player gets and where, what the other
* machines are told, the calls that every machine works out by itself, and the cleanup.
* Invisible helipads stand in for the plants, so their places and heights are known.
* What the birds look and sound like is nothing a test can tell.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["avifauna"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

// a stand-in for a plant of a height, offset from the player: [plant, [where the birds sit ASL, height]]
autotest_helper_fnc_avifaunaPlant = {
    params ["_offset", "_height"];
    private _plant = createVehicle ["Land_HelipadEmpty_F", (getPosATL player) vectorAdd _offset, [], 0, "CAN_COLLIDE"];
    autotest_avifaunaObjects pushBack _plant;
    [_plant, [(getPosASL _plant) vectorAdd [0, 0, _height * 0.8], _height]]
};

// the flocks that the other machines know: name -> value
autotest_helper_fnc_avifaunaPublic = {
    private _namespace = missionNamespace getVariable ["storm_fx_avifauna_flocks", objNull];
    private _flocks = createHashMap;
    {
        if ( (_x select [0, 6]) == "flock_" && { !isNil { _namespace getVariable _x } } ) then { _flocks set [_x, _namespace getVariable _x] };
    } forEach allVariables _namespace;
    _flocks
};

// the flocks of the server of a kind
autotest_helper_fnc_avifaunaOfKind = {
    params ["_kind"];
    (values storm_fx_avifauna_record) select { (_x get "kind") isEqualTo _kind }
};

// the calls of a flock in the first slots, worked out in one go so that no run of the server gets in between
autotest_helper_fnc_avifaunaCalls = {
    params ["_name", "_slots"];
    private _calls = [];
    isNil {
        for "_slot" from 0 to (_slots - 1) do {
            { if ( (_x select 0) isEqualTo _name ) then { _calls pushBack [_slot, _x select 1] } } forEach ([_slot, true] call storm_fx_avifauna_fnc_slot);
        };
    };
    _calls
};

[
    ["Config and sounds", {
        autotest_avifaunaObjects = [];

        private _config = [] call storm_fx_avifauna_fnc_getConfig;
        // no new flock flies in from far away, so the tests know where every flock is
        autotest_avifaunaArrive = _config get "arriveshare";
        _config set ["arriveshare", 0];
        private _kinds = keys (_config get "kinds");
        _kinds sort true;
        ["the kinds of flocks", _kinds, ["group", "pair"]] call autotest_fnc_checkEqual;
        ["a pair is two birds", [_config get "kinds" get "pair" get "countmin", _config get "kinds" get "pair" get "countmax"], [2, 2]] call autotest_fnc_checkEqual;
        ["a pair inherits the moods of a group", count (_config get "kinds" get "pair" get "moods" get "uneasy" get "sounds") > 0] call autotest_fnc_check;

        private _missing = [];
        {
            private _sounds = _y get "sounds";
            { { if ( !fileExists _x ) then { _missing pushBack _x } } forEach _y } forEach _sounds;
            {
                private _kind = _x;
                {
                    private _mood = _x;
                    { if ( !((toLowerANSI _x) in _sounds) ) then { _missing pushBack format ["%1 %2 %3", _kind, _mood, _x] } } forEach (_y get "sounds");
                } forEach (_y get "moods");
            } forEach (_config get "kinds");
        } forEach (_config get "species");
        ["every sound is there and every mood names sounds of the species", _missing, []] call autotest_fnc_checkEqual;

        ["Altis has fewer crows than a forest", [] call storm_fx_avifauna_fnc_getTerrain, [0.6, 0.5]] call autotest_fnc_checkEqual;
        ["'on every terrain' leaves a terrain with crows alone", ([2] call storm_fx_avifauna_fnc_getTerrain) select 0, 0.6] call autotest_fnc_checkEqual;
        private _estimate = [] call storm_fx_avifauna_fnc_estimateTerrain;
        ["an estimate is never 0", _estimate >= 0.2 && { _estimate <= 1 }, _estimate] call autotest_fnc_check;
    }],

    ["Off by default, and the chain", {
        sleep 5;
        ["no flock while the birds are off", count storm_fx_avifauna_record, 0] call autotest_fnc_checkEqual;
        ["nothing for the other machines", count (call autotest_helper_fnc_avifaunaPublic), 0] call autotest_fnc_checkEqual;

        private _fnc_values = {
            private _values = [] call storm_fx_avifauna_fnc_getValues;
            [_values get "mode", _values get "amount", _values get "sensitivity"]
        };
        ["the CBA settings are the last link", call _fnc_values, [0, 1, 1]] call autotest_fnc_checkEqual;

        storm_fx_avifauna_module = createHashMapFromArray [["mode", 2], ["amount", 0.5]];
        ["the module counts before them, for the values it has", call _fnc_values, [2, 0.5, 1]] call autotest_fnc_checkEqual;

        storm_fx_avifauna_amount = 2;
        storm_fx_avifauna_mode = false;
        ["a script variable counts before the module", call _fnc_values, [0, 2, 1]] call autotest_fnc_checkEqual;
        storm_fx_avifauna_mode = true;
        ["true turns the birds on", (call _fnc_values) select 0, 1] call autotest_fnc_checkEqual;

        storm_fx_avifauna_module = nil;
        storm_fx_avifauna_amount = nil;
        storm_fx_avifauna_mode = nil;
    }],

    ["Flocks around a player", {
        // the plants of the test instead of those of the terrain
        autotest_avifaunaFind = storm_fx_avifauna_definition get "findPlants";
        autotest_avifaunaPlants = createHashMapFromArray [
            ["group", [[[120, 0, 0], 17.5] call autotest_helper_fnc_avifaunaPlant, [[0, 150, 0], 17.5] call autotest_helper_fnc_avifaunaPlant, [[-130, -60, 0], 17.5] call autotest_helper_fnc_avifaunaPlant]],
            ["pair",  [[[60, 60, 0], 5] call autotest_helper_fnc_avifaunaPlant, [[-70, 50, 0], 5] call autotest_helper_fnc_avifaunaPlant, [[0, -90, 0], 5] call autotest_helper_fnc_avifaunaPlant]]
        ];
        storm_fx_avifauna_definition set ["findPlants", {
            params ["", "", "", "_request"];
            (autotest_avifaunaPlants get (_request get "kind")) select { damage (_x select 0) < 1 }
        }];

        // 6 flocks for a group of 4 or more: Altis has 0.6 of them
        storm_fx_avifauna_amount = 1 / 0.6;
        storm_fx_avifauna_mode = 1;

        ["a lone player gets three flocks", [{ count storm_fx_avifauna_record == 3 }, 30] call autotest_fnc_waitFor, count storm_fx_avifauna_record] call autotest_fnc_check;
        ["one group and two pairs", [count (["group"] call autotest_helper_fnc_avifaunaOfKind), count (["pair"] call autotest_helper_fnc_avifaunaOfKind)], [1, 2]] call autotest_fnc_checkEqual;
        sleep 6;
        ["and no more than that", count storm_fx_avifauna_record, 3] call autotest_fnc_checkEqual;

        private _public = call autotest_helper_fnc_avifaunaPublic;
        ["the other machines know all three", count _public, 3] call autotest_fnc_checkEqual;

        private _group = (["group"] call autotest_helper_fnc_avifaunaOfKind) select 0;
        private _value = _public getOrDefault [format ["flock_%1", _group get "id"], []];
        _value params [["_revision", -1], ["_kind", ""], ["_count", -1], ["_seed", -1], ["_mood", ""], ["_position", []], ["_flight", -1]];
        ["what they know of the group", [_revision, _kind, _mood, _flight], [1, "group", "calm", []]] call autotest_fnc_checkEqual;
        ["the number of birds follows the height of the plant", _count, 8] call autotest_fnc_checkEqual;
        ["it sits in the upper part of its plant", _position, (getPosASL (_group get "home")) vectorAdd [0, 0, 14]] call autotest_fnc_checkEqual;
        ["its seed is a whole number below 1000", _seed >= 0 && { _seed < 1000 } && { _seed isEqualTo floor _seed }, _seed] call autotest_fnc_check;
        ["a pair has two birds", ((["pair"] call autotest_helper_fnc_avifaunaOfKind) select 0) get "count", 2] call autotest_fnc_checkEqual;

        ["the first run started this machine", missionNamespace getVariable ["storm_fx_avifauna_isStarted", false]] call autotest_fnc_check;
    }],

    ["Calls", {
        private _group = (["group"] call autotest_helper_fnc_avifaunaOfKind) select 0;
        private _name = format ["flock_%1", _group get "id"];
        private _seed = _group get "seed";

        private _calls = [];
        private _again = [];
        private _silent = [];
        private _played = [];
        isNil {
            private _rate = storm_fx_avifauna_rate;
            storm_fx_avifauna_rate = 1;
            _calls = [_name, 600] call autotest_helper_fnc_avifaunaCalls;
            _again = [_name, 600] call autotest_helper_fnc_avifaunaCalls;
            _played = [_name, (_calls param [0, [0]]) select 0, true] call storm_fx_avifauna_fnc_playCall;
            storm_fx_avifauna_rate = 0;
            _silent = [_name, 600] call autotest_helper_fnc_avifaunaCalls;
            storm_fx_avifauna_rate = _rate;
        };

        // a calm group calls 3 times a minute: in every fifth slot of 4 seconds
        ["a calm group calls about 3 times a minute", count _calls > 80 && { count _calls < 160 }, count _calls] call autotest_fnc_check;
        ["worked out twice, the calls are the same", _calls, _again] call autotest_fnc_checkEqual;
        ["every call starts within its slot", _calls findIf { (_x select 1) < 0 || { (_x select 1) > 3.5 } }, -1] call autotest_fnc_checkEqual;
        ["no call while all flocks are silent", _silent, []] call autotest_fnc_checkEqual;

        _played params [["_file", ""], ["_place", []], ["_pitch", 0]];
        ["a call is a sound of the addon", fileExists _file, _file] call autotest_fnc_check;
        ["it comes from where the flock sits", _place, _group get "position"] call autotest_fnc_checkEqual;
        ["every flock has its own voice", _pitch >= 0.92 && { _pitch <= 1.08 }, _pitch] call autotest_fnc_check;

        // the numbers of the slots must not follow a pattern
        private _draws = [];
        for "_slot" from 0 to 599 do { _draws pushBack ([_seed, _slot, 0] call storm_fx_avifauna_fnc_draw) };
        private _mean = 0;
        { _mean = _mean + _x / 600 } forEach _draws;
        ["the numbers of the slots are spread evenly", _mean > 0.45 && { _mean < 0.55 }, _mean] call autotest_fnc_check;
        private _rising = 0;
        for "_i" from 1 to 599 do { if ( (_draws select _i) > (_draws select (_i - 1)) ) then { _rising = _rising + 1 } };
        ["and go up as often as down", _rising > 250 && { _rising < 350 }, _rising] call autotest_fnc_check;
        ["another purpose gives another number", ([_seed, 7, 0] call storm_fx_avifauna_fnc_draw) isNotEqualTo ([_seed, 7, 1] call storm_fx_avifauna_fnc_draw)] call autotest_fnc_check;

        (date call BIS_fnc_sunriseSunsetTime) params ["_sunrise"];
        ["by day the flocks call as their mood says", [_sunrise + 3, 1, 0] call storm_fx_avifauna_fnc_getRate, 1] call autotest_fnc_checkEqual;
        ["at night they are silent", [2, 0, 0] call storm_fx_avifauna_fnc_getRate, 0] call autotest_fnc_checkEqual;
        ["more after sunrise", ([_sunrise + 0.1, 1, 0] call storm_fx_avifauna_fnc_getRate) toFixed 2, "1.60"] call autotest_fnc_checkEqual;
        ["less in rain", ([_sunrise + 3, 1, 1] call storm_fx_avifauna_fnc_getRate) toFixed 2, "0.40"] call autotest_fnc_checkEqual;
    }],

    ["A calm move, and a flock that flies in", {
        private _group = (["group"] call autotest_helper_fnc_avifaunaOfKind) select 0;
        private _home = _group get "home";

        // the birds only move by day
        if ( storm_fx_avifauna_rate > 0 ) then {
            _group set ["timeMove", 0];
            ["when its time has come, a calm group moves to another plant", [{ ((_this get "flight") param [0, ""]) isEqualTo "move" }, 10, _group] call autotest_fnc_waitFor, _group get "flight"] call autotest_fnc_check;
            ["one of the two that are free", (_group get "home") isNotEqualTo _home && { (_group get "home") in ((autotest_avifaunaPlants get "group") apply { _x select 0 }) }, _group get "home"] call autotest_fnc_check;
            ["its next move is minutes away", (_group get "timeMove") - CBA_missionTime > 400, (_group get "timeMove") - CBA_missionTime] call autotest_fnc_check;
            isNil { [_group] call storm_fx_avifauna_fnc_land };
            ["still the same three flocks", count storm_fx_avifauna_record, 3] call autotest_fnc_checkEqual;
        } else {
            ["at night no flock moves (the mission runs at night, so the move isn't tested)", true] call autotest_fnc_check;
        };
    }],

    ["A flock that nobody is near", {
        private _pair = (["pair"] call autotest_helper_fnc_avifaunaOfKind) select 0;
        private _id = _pair get "id";
        private _name = format ["flock_%1", _id];

        // its plant is now far away
        private _far = ([[3000, 0, 0], 5] call autotest_helper_fnc_avifaunaPlant) select 0;
        _pair set ["home", _far];

        ["the other machines don't know it any more", [{ !(_this in (call autotest_helper_fnc_avifaunaPublic)) }, 10, _name] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["the server remembers it", _id in storm_fx_avifauna_record] call autotest_fnc_check;
        ["another pair takes its place near the player", [{ count (call autotest_helper_fnc_avifaunaPublic) == 3 }, 15] call autotest_fnc_waitFor, count (call autotest_helper_fnc_avifaunaPublic)] call autotest_fnc_check;

        _pair set ["timeNear", CBA_missionTime - 1801];
        ["after half an hour it is forgotten", [{ !(_this in storm_fx_avifauna_record) }, 10, _id] call autotest_fnc_waitFor] call autotest_fnc_check;

        // a plant that is destroyed
        private _group = (["group"] call autotest_helper_fnc_avifaunaOfKind) select 0;
        private _groupId = _group get "id";
        (_group get "home") setDamage [1, false];
        ["a flock whose plant is destroyed is gone", [{ !(_this in storm_fx_avifauna_record) }, 10, _groupId] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["and another group takes a plant that stands", [{ count (["group"] call autotest_helper_fnc_avifaunaOfKind) == 1 }, 15] call autotest_fnc_waitFor] call autotest_fnc_check;
    }],

    ["Limit of the map", {
        private _before = keys (call autotest_helper_fnc_avifaunaPublic);
        _before sort true;

        storm_fx_avifauna_set_flocksMax = 2;
        ["with a limit of two, the player has two flocks", [{ count (call autotest_helper_fnc_avifaunaPublic) == 2 }, 15] call autotest_fnc_waitFor, count (call autotest_helper_fnc_avifaunaPublic)] call autotest_fnc_check;
        private _kinds = (values (call autotest_helper_fnc_avifaunaPublic)) apply { _x select 1 };
        _kinds sort true;
        ["still one group and one pair", _kinds, ["group", "pair"]] call autotest_fnc_checkEqual;

        storm_fx_avifauna_set_flocksMax = 12;
        ["without it, three again", [{ count (call autotest_helper_fnc_avifaunaPublic) == 3 }, 15] call autotest_fnc_waitFor, count (call autotest_helper_fnc_avifaunaPublic)] call autotest_fnc_check;
        private _after = keys (call autotest_helper_fnc_avifaunaPublic);
        _after sort true;
        ["the flock that was only remembered is back, not a new one", _after, _before] call autotest_fnc_checkEqual;
    }],

    ["Turned off", {
        storm_fx_avifauna_amount = 0;
        ["with an amount of 0 the flocks go", [{ count (call autotest_helper_fnc_avifaunaPublic) == 0 }, 20] call autotest_fnc_waitFor, count (call autotest_helper_fnc_avifaunaPublic)] call autotest_fnc_check;
        ["the server still remembers them", count storm_fx_avifauna_record > 0] call autotest_fnc_check;

        storm_fx_avifauna_amount = nil;
        storm_fx_avifauna_mode = nil;
        ["turned off, nothing is remembered", [{ count storm_fx_avifauna_record == 0 }, 20] call autotest_fnc_waitFor, count storm_fx_avifauna_record] call autotest_fnc_check;
        ["and the other machines know no flock", count (call autotest_helper_fnc_avifaunaPublic), 0] call autotest_fnc_checkEqual;

        storm_fx_avifauna_definition set ["findPlants", autotest_avifaunaFind];
        ([] call storm_fx_avifauna_fnc_getConfig) set ["arriveshare", autotest_avifaunaArrive];
        autotest_avifaunaArrive = nil;
        { deleteVehicle _x } forEach autotest_avifaunaObjects;
        autotest_avifaunaObjects = [];
        autotest_avifaunaPlants = nil;
        autotest_avifaunaFind = nil;
    }]
]
