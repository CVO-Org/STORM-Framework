/*
* Author: Zorn
* What frightens the birds of fx_avifauna and what they do then: the fright of a place and of a flock, the points of a noise, the
* path of a flight, the four levels, the way back, what a flock gets used to, a calm move, an earthquake, a flock that takes its neighbour with it, the limit of flocks in the air, what
* the machine of a shooter reports, a storm, lightning, and what a player hears at a take-off.
* The birds stay off: the flocks are set like a script would, so nothing else places one. Invisible helipads stand in for the
* plants, and the test says which plant a flock finds. A flight is ended by hand instead of waiting for it.
* What a flight looks like is nothing a test can tell.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["avifaunaFright"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

// a stand-in for a plant of a height, offset from the player: [plant, [where the birds sit ASL, height]]
autotest_helper_fnc_frightPlant = {
    params ["_offset", "_height"];
    private _plant = createVehicle ["Land_HelipadEmpty_F", (getPosATL player) vectorAdd _offset, [], 0, "CAN_COLLIDE"];
    autotest_frightObjects pushBack _plant;
    [_plant, [(getPosASL _plant) vectorAdd [0, 0, _height * 0.8], _height]]
};

// a flock of a kind in a new stand-in, set like a script would
autotest_helper_fnc_frightFlock = {
    params ["_kind", "_offset", "_height"];
    ([_offset, _height] call autotest_helper_fnc_frightPlant) params ["_plant", "_perch"];
    [_kind, _plant, _perch, true] call storm_fx_avifauna_fnc_addFlock
};

// the flock sits at home again and nothing is afraid. Call it within isNil
autotest_helper_fnc_frightReset = {
    params ["_flock"];
    if ( (_flock get "flight") isNotEqualTo [] ) then { _flock set ["flight", []] };
    _flock set ["isHidden", false];
    _flock set ["fright", [0, 0]];
    _flock set ["timeReaction", 0];
    _flock set ["level", 0];
    _flock set ["place", _flock get "home"];
    _flock set ["position", _flock get "homePosition"];
    _flock set ["mood", "calm"];
    _flock set ["habits", createHashMap];
    storm_fx_avifauna_cells = createHashMap;
    storm_fx_avifauna_retreats = createHashMap;
    [_flock] call storm_fx_avifauna_fnc_publish;
};

// what the other machines know of a flock, empty if they don't know it
autotest_helper_fnc_frightValue = {
    params ["_flock"];
    (missionNamespace getVariable ["storm_fx_avifauna_flocks", objNull]) getVariable [format ["flock_%1", _flock get "id"], []]
};

[
    ["Fright of a place and of a flock", {
        autotest_frightObjects = [];

        private _place = [1000, 1000, 0];
        private _added = [];
        private _values = [];
        isNil {
            private _cells = storm_fx_avifauna_cells;
            private _quietTime = storm_fx_avifauna_set_quietTime;
            storm_fx_avifauna_cells = createHashMap;
            storm_fx_avifauna_set_quietTime = 1;

            _added = [4, _place, 100] call storm_fx_avifauna_fnc_addPoints;
            _values = [
                [_place, [0, 0], 100] call storm_fx_avifauna_fnc_getFright,
                [_place, [0, 0], 400] call storm_fx_avifauna_fnc_getFright,
                [[1250, 1000, 0], [0, 0], 400] call storm_fx_avifauna_fnc_getFright,
                [[1450, 1000, 0], [0, 0], 400] call storm_fx_avifauna_fnc_getFright,
                [[5000, 5000, 0], [8, 100], 400] call storm_fx_avifauna_fnc_getFright,
                [_place, [1, 400], 400, 1.5] call storm_fx_avifauna_fnc_getFright,
                ([2, [3, 100], 400] call storm_fx_avifauna_fnc_addPoints) select 0
            ];
            storm_fx_avifauna_set_quietTime = 2;
            _values pushBack ([[5000, 5000, 0], [8, 100], 700] call storm_fx_avifauna_fnc_getFright);

            storm_fx_avifauna_set_quietTime = _quietTime;
            storm_fx_avifauna_cells = _cells;
        };
        _values = _values apply { _x toFixed 2 };

        ["points for a place come back with their time", _added, [4, 100]] call autotest_fnc_checkEqual;
        ["a place is as afraid as its points", _values select 0, "4.00"] call autotest_fnc_checkEqual;
        ["half of it is left after five minutes", _values select 1, "2.00"] call autotest_fnc_checkEqual;
        ["the cell next to it counts too", _values select 2, "2.00"] call autotest_fnc_checkEqual;
        ["the one after that doesn't", _values select 3, "0.00"] call autotest_fnc_checkEqual;
        ["a flock carries its own fright with it", _values select 4, "4.00"] call autotest_fnc_checkEqual;
        ["the place counts up to the limit that is asked for", _values select 5, "1.50"] call autotest_fnc_checkEqual;
        ["new points are added to what is left of the old ones", _values select 6, "3.50"] call autotest_fnc_checkEqual;
        ["twice the quiet time, twice as long", _values select 7, "4.00"] call autotest_fnc_checkEqual;
    }],

    ["Points of a noise", {
        private _birds = [0, 0, 0];
        {
            _x params ["_text", "_arguments", "_points"];
            [_text, (_arguments call storm_fx_avifauna_fnc_getPoints) select 0, _points] call autotest_fnc_checkEqual;
        } forEach [
            ["a shot nearby",                          [_birds, [50, 0, 0], "shot"], 2],
            ["a shot further away counts less",        [_birds, [150, 0, 0], "shot"], 1],
            ["a shot out of hearing",                  [_birds, [250, 0, 0], "shot"], 0],
            ["a suppressed shot next to the birds",    [_birds, [40, 0, 0], "suppressed"], 1],
            ["a suppressed shot a little further",     [_birds, [60, 0, 0], "suppressed"], 0],
            ["an explosion far away",                  [_birds, [390, 0, 0], "explosion"], 4],
            ["lightning is like an explosion",         [_birds, [390, 0, 0], "lightning"], 4],
            ["and so is debris",                       [_birds, [390, 0, 0], "debris"], 4],
            ["a cause that doesn't exist",             [_birds, [50, 0, 0], "nothing"], 0],
            ["a bullet that passes close, from afar",  [[10, 250, 0], _birds, "shot", [0, 1, 0]], 4],
            ["a bullet that passes further away",      [[30, 250, 0], _birds, "shot", [0, 1, 0]], 0],
            ["behind the shooter only the bang",       [[10, -50, 0], _birds, "shot", [0, 1, 0]], 2],
            ["twice as sensitive: further, and more",  [_birds, [350, 0, 0], "shot", [], 2], 2],
            ["half as sensitive: not as far",          [_birds, [150, 0, 0], "shot", [], 0.5], 0]
        ];

        private _labels = [
            [_birds, [50, 0, 0], "shot"],
            [_birds, [150, 0, 0], "shot"],
            [[10, 250, 0], _birds, "shot", [0, 1, 0]],
            [_birds, [390, 0, 0], "lightning"]
        ] apply { (_x call storm_fx_avifauna_fnc_getPoints) select 1 };
        ["what a noise was for the birds", _labels, ["shot", "farshot", "bullet", "lightning"]] call autotest_fnc_checkEqual;
    }],

    ["A path that every machine works out", {
        private _from = (getPosASL player) vectorAdd [0, 0, 20];
        private _to = _from vectorAdd [300, 0, 0];
        private _flight = ["nearby", _from, _to, 100, 40, 30];

        ["a flock that sits is where it sits", [_to, [], 5, 100] call storm_fx_avifauna_fnc_getPosition, _to] call autotest_fnc_checkEqual;
        ["before the take-off it is where it starts", [_to, _flight, 4, 90] call storm_fx_avifauna_fnc_getPosition, _from] call autotest_fnc_checkEqual;
        ["at the take-off too", [_to, _flight, 4, 100] call storm_fx_avifauna_fnc_getPosition, _from] call autotest_fnc_checkEqual;
        ["at the end it is where it lands", [_to, _flight, 4, 140] call storm_fx_avifauna_fnc_getPosition, _to] call autotest_fnc_checkEqual;
        ["and after that", [_to, _flight, 4, 200] call storm_fx_avifauna_fnc_getPosition, _to] call autotest_fnc_checkEqual;

        private _middle = [_to, _flight, 4, 120] call storm_fx_avifauna_fnc_getPosition;
        ["worked out twice, the place is the same", [_to, _flight, 4, 120] call storm_fx_avifauna_fnc_getPosition, _middle] call autotest_fnc_checkEqual;
        ["the path is no straight line", _middle distance (_from vectorAdd [150, 0, 0]) > 20, _middle] call autotest_fnc_check;
        ["the flock rises on its way", (_middle select 2) > (_from select 2) + 10, _middle] call autotest_fnc_check;
        private _other = [_to, _flight, 5, 120] call storm_fx_avifauna_fnc_getPosition;
        ["another flock takes the other side", ((_middle select 1) - (_from select 1)) * ((_other select 1) - (_from select 1)) < 0, [_middle, _other]] call autotest_fnc_check;

        private _circle = ["startle", _from, _from, 100, 30, 25];
        ["a startled flock starts in its plant", [_from, _circle, 4, 100] call storm_fx_avifauna_fnc_getPosition, _from] call autotest_fnc_checkEqual;
        ["and ends in it", [_from, _circle, 4, 130] call storm_fx_avifauna_fnc_getPosition, _from] call autotest_fnc_checkEqual;
        private _far = 0;
        private _low = 0;
        for "_time" from 101 to 129 do {
            private _point = [_from, _circle, 4, _time] call storm_fx_avifauna_fnc_getPosition;
            _far = _far max (_point distance2D _from);
            if ( (_point select 2) < getTerrainHeightASL _point ) then { _low = _low + 1 };
        };
        ["in between it circles over the area", _far > 20, _far] call autotest_fnc_check;
        ["and never goes into the ground", _low, 0] call autotest_fnc_checkEqual;

        // its birds follow this path, so nothing on it is faster or steeper than a crow flies. High up, where no hill lifts it
        private _high = _from vectorAdd [0, 0, 300];
        private _highTo = _to vectorAdd [0, 0, 300];
        private _fnc_fastest = {
            params ["_position", "_path", "_seed", ["_seconds", -1]];
            _path params ["", "", "", "_timeStart", "_duration"];
            // a circle has no end: some minutes of it
            if ( _seconds > 0 ) then { _duration = _seconds };
            private _fastest = [0, 0];
            private _last = [_position, _path, _seed, _timeStart] call storm_fx_avifauna_fnc_getPosition;
            for "_step" from 1 to (_duration * 10) do {
                private _point = [_position, _path, _seed, _timeStart + _step / 10] call storm_fx_avifauna_fnc_getPosition;
                _fastest = [(_fastest select 0) max (10 * (_point distance _last)), (_fastest select 1) max (10 * abs ((_point select 2) - (_last select 2)))];
                _last = _point;
            };
            _fastest
        };
        private _speeds = [];
        {
            _speeds pushBack ([_highTo, ["nearby", _high, _highTo, 100, 27, 40], _x] call _fnc_fastest);
            _speeds pushBack ([_high, ["startle", _high, _high, 100, 20, 40], _x] call _fnc_fastest);
            _speeds pushBack ([_high, ["startle", _high, _high, 100, 60, 18], _x] call _fnc_fastest);
            // crows that circle: from far away and higher, from just outside the ring, from inside it, and from below it
            _speeds pushBack ([_high, ["circle", _high vectorAdd [600, 200, 90], _high, 100, 1e6, 30], _x, 300] call _fnc_fastest);
            _speeds pushBack ([_high, ["circle", _high vectorAdd [48, 10, 28], _high, 100, 1e6, 30], _x, 120] call _fnc_fastest);
            _speeds pushBack ([_high, ["circle", _high vectorAdd [5, 0, 30], _high, 100, 1e6, 30], _x, 120] call _fnc_fastest);
            _speeds pushBack ([_high, ["circle", _high vectorAdd [20, 0, 0], _high, 100, 1e6, 30], _x, 120] call _fnc_fastest);
        } forEach [4, 5, 6, 7];
        ["on no path a flock is faster than 16 m/s, or climbs and sinks faster than 5 m/s", _speeds select { (_x select 0) > 16 || { (_x select 1) > 5 } }, []] call autotest_fnc_checkEqual;
        ["and on every path it gets faster than 6 m/s", _speeds select { (_x select 0) < 6 }, []] call autotest_fnc_checkEqual;
    }],

    ["A flock takes off by how afraid it is", {
        // the plants a flock finds are those the test names
        autotest_frightFind = storm_fx_avifauna_definition get "findPlants";
        autotest_frightFree = [];
        storm_fx_avifauna_definition set ["findPlants", { +autotest_frightFree }];

        // no flock takes its neighbour with it, except where a test wants it to
        private _contagion = ([] call storm_fx_avifauna_fnc_getConfig) get "causes" get "contagion";
        autotest_frightChance = _contagion get "chance";
        _contagion set ["chance", 0];

        autotest_frightFlock = ["group", [200, 0, 0], 17.5] call autotest_helper_fnc_frightFlock;
        private _flock = autotest_frightFlock;
        private _perch = _flock get "homePosition";
        ["a flock that a script set is told to the others while the birds are off", [{ _this get "isPublic" }, 10, _flock] call autotest_fnc_waitFor] call autotest_fnc_check;

        // a shot just out of its distance
        private _ids = [];
        isNil {
            [_flock] call autotest_helper_fnc_frightReset;
            _ids = [_perch vectorAdd [250, 0, 0], "shot"] call storm_fx_avifauna_fnc_disturb;
        };
        ["a shot just out of its distance makes it uneasy, and it stays", [_ids, _flock get "flight", _flock get "mood"], [[], [], "uneasy"]] call autotest_fnc_checkEqual;
        ["the other machines know its mood", (_flock call autotest_helper_fnc_frightValue) param [4, ""], "uneasy"] call autotest_fnc_checkEqual;
        isNil {
            [_flock] call autotest_helper_fnc_frightReset;
            _ids = [_perch vectorAdd [350, 0, 0], "shot"] call storm_fx_avifauna_fnc_disturb;
        };
        ["a shot further away doesn't", [_ids, _flock get "mood"], [[], "calm"]] call autotest_fnc_checkEqual;

        // a suppressed shot next to it
        isNil {
            [_flock] call autotest_helper_fnc_frightReset;
            _ids = [_perch vectorAdd [40, 0, 0], "suppressed"] call storm_fx_avifauna_fnc_disturb;
        };
        ["a suppressed shot next to the flock frightens it", _ids, [_flock get "id"]] call autotest_fnc_checkEqual;
        ["it is only startled, and stays at home", [(_flock get "flight") param [0, ""], _flock get "level", _flock get "mood"], ["startle", 0, "flight"]] call autotest_fnc_checkEqual;
        ["the other machines know the flight", (((_flock call autotest_helper_fnc_frightValue) param [6, []]) param [0, ""]), "startle"] call autotest_fnc_checkEqual;

        private _revision = _flock get "revision";
        isNil { [_perch vectorAdd [40, 0, 0], "suppressed"] call storm_fx_avifauna_fnc_disturb };
        ["one burst is one flight", _flock get "revision", _revision] call autotest_fnc_checkEqual;
        ["but the second shot counts", ((_flock get "fright") select 0) > 1.5, _flock get "fright"] call autotest_fnc_check;

        isNil { [_flock] call storm_fx_avifauna_fnc_land };
        ["after its flight it sits and is uneasy", [_flock get "flight", _flock get "mood"], [[], "uneasy"]] call autotest_fnc_checkEqual;
        _flock set ["timeMood", 0];
        ["and calm again after a while", [{ (_this get "mood") isEqualTo "calm" }, 10, _flock] call autotest_fnc_waitFor, _flock get "mood"] call autotest_fnc_check;

        // a shot
        private _near = [[400, 0, 0], 17.5] call autotest_helper_fnc_frightPlant;
        isNil {
            [_flock] call autotest_helper_fnc_frightReset;
            autotest_frightFree = [_near];
            [_perch vectorAdd [50, 0, 0], "shot"] call storm_fx_avifauna_fnc_disturb;
        };
        ["a shot makes it move to a plant nearby", [(_flock get "flight") param [0, ""], _flock get "level"], ["nearby", 2]] call autotest_fnc_checkEqual;
        ["which is the one it found", [_flock get "place", _flock get "position"], [_near select 0, (_near select 1) select 0]] call autotest_fnc_checkEqual;

        isNil { [_flock] call storm_fx_avifauna_fnc_land };
        sleep 5;
        ["it stays away while its home isn't calm", [_flock get "level", _flock get "flight"], [2, []]] call autotest_fnc_checkEqual;

        isNil {
            _flock set ["fright", [0, 0]];
            storm_fx_avifauna_cells = createHashMap;
        };
        ["and flies home when it is", [{ ((_this get "flight") param [0, ""]) isEqualTo "home" }, 10, _flock] call autotest_fnc_waitFor, _flock get "flight"] call autotest_fnc_check;
        isNil { [_flock] call storm_fx_avifauna_fnc_land };
        ["where it sits in its own plant again", [_flock get "level", _flock get "place"], [0, _flock get "home"]] call autotest_fnc_checkEqual;
    }],

    ["A flock gets used to what doesn't harm it", {
        private _flock = autotest_frightFlock;
        private _perch = _flock get "homePosition";

        // six shots from far away, each after the flock has landed and all is calm again
        private _lifted = [];
        isNil {
            [_flock] call autotest_helper_fnc_frightReset;
            autotest_frightFree = [];
            for "_i" from 1 to 6 do {
                _flock set ["flight", []];
                _flock set ["fright", [0, 0]];
                _flock set ["timeReaction", 0];
                storm_fx_avifauna_cells = createHashMap;
                [_perch vectorAdd [150, 0, 0], "shot"] call storm_fx_avifauna_fnc_disturb;
                _lifted pushBack ((_flock get "flight") isNotEqualTo []);
            };
        };
        ["five far shots lift the flock, the sixth doesn't any more", _lifted, [true, true, true, true, true, false]] call autotest_fnc_checkEqual;

        private _habits = -1;
        private _again = false;
        isNil {
            _flock set ["flight", []];
            _flock set ["timeReaction", 0];
            [_perch vectorAdd [0, -250, 0], "shot", [0, 1, 0]] call storm_fx_avifauna_fnc_disturb;
            _habits = count (_flock get "habits");

            [_flock] call autotest_helper_fnc_frightReset;
            [_perch vectorAdd [150, 0, 0], "shot"] call storm_fx_avifauna_fnc_disturb;
            _again = (_flock get "flight") isNotEqualTo [];
            [_flock] call autotest_helper_fnc_frightReset;
        };
        ["a bullet that passes close ends that", _habits, 0] call autotest_fnc_checkEqual;
        ["so the next far shot lifts it again", _again] call autotest_fnc_check;
    }],

    ["A calm move to another plant", {
        private _flock = autotest_frightFlock;
        private _name = format ["flock_%1", _flock get "id"];
        private _home = [_flock get "home", _flock get "homePosition"];
        private _next = [[350, 100, 0], 17.5] call autotest_helper_fnc_frightPlant;

        private _flight = [];
        isNil {
            [_flock] call autotest_helper_fnc_frightReset;
            autotest_frightFree = [_next];
            _flight = [_flock, 5, nil, false] call storm_fx_avifauna_fnc_takeOff;
        };
        ["a calm flock moves to a plant nearby", _flight param [0, ""], "move"] call autotest_fnc_checkEqual;
        ["which is its home from then on", [_flock get "home", _flock get "homePosition", _flock get "level"], [_next select 0, (_next select 1) select 0, 0]] call autotest_fnc_checkEqual;
        ["no bird warns before it", ([_name, _flock call autotest_helper_fnc_frightValue, true] call storm_fx_avifauna_fnc_showTakeOff) param [0, "none"], ""] call autotest_fnc_checkEqual;

        isNil { [_flock] call storm_fx_avifauna_fnc_land };
        ["there it sits and is calm", [_flock get "flight", _flock get "mood"], [[], "calm"]] call autotest_fnc_checkEqual;

        isNil {
            autotest_frightFree = [];
            _flight = [_flock, 5, nil, false] call storm_fx_avifauna_fnc_takeOff;
        };
        ["without another plant it stays", [_flight, _flock get "flight"], [[], []]] call autotest_fnc_checkEqual;

        // back to where the other tests expect it
        isNil {
            _flock set ["home", _home select 0];
            _flock set ["homePosition", _home select 1];
            [_flock] call autotest_helper_fnc_frightReset;
        };
    }],

    ["An explosion, and no plant to go to", {
        private _flock = autotest_frightFlock;
        private _perch = _flock get "homePosition";

        private _retreat = [[900, 0, 0], 17.5] call autotest_helper_fnc_frightPlant;
        isNil {
            [_flock] call autotest_helper_fnc_frightReset;
            autotest_frightFree = [_retreat];
            [_perch vectorAdd [100, 0, 0], "explosion"] call storm_fx_avifauna_fnc_disturb;
        };
        ["an explosion sends it to a retreat", [(_flock get "flight") param [0, ""], _flock get "level"], ["retreat", 3]] call autotest_fnc_checkEqual;
        ["which the flocks of its area remember", (values storm_fx_avifauna_retreats) apply { _x select 0 }, [_retreat select 0]] call autotest_fnc_checkEqual;

        // disturbed at the retreat, and there is no other plant
        isNil {
            [_flock] call storm_fx_avifauna_fnc_land;
            _flock set ["timeReaction", 0];
            [(_flock get "position") vectorAdd [40, 0, 0], "suppressed"] call storm_fx_avifauna_fnc_disturb;
        };
        ["disturbed there, with no other plant, it leaves the area", [(_flock get "flight") param [0, ""], _flock get "level"], ["leave", 4]] call autotest_fnc_checkEqual;

        isNil { [_flock] call storm_fx_avifauna_fnc_land };
        ["the other machines don't know it any more", [_flock get "isPublic", _flock call autotest_helper_fnc_frightValue], [false, []]] call autotest_fnc_checkEqual;
        sleep 5;
        ["the server remembers it", (_flock get "id") in storm_fx_avifauna_record] call autotest_fnc_check;

        isNil {
            _flock set ["fright", [0, 0]];
            storm_fx_avifauna_cells = createHashMap;
        };
        ["when its home is calm it comes back", [{ ((_this get "flight") param [0, ""]) isEqualTo "arrive" }, 10, _flock] call autotest_fnc_waitFor, _flock get "flight"] call autotest_fnc_check;
        ["from far away", (((_flock get "flight") param [1, _perch]) distance2D _perch) > 1400, _flock get "flight"] call autotest_fnc_check;
        ["and the other machines know it again", [{ _this get "isPublic" }, 10, _flock] call autotest_fnc_waitFor] call autotest_fnc_check;
        isNil { [_flock] call storm_fx_avifauna_fnc_land };
        ["until it sits at home", [_flock get "level", _flock get "place"], [0, _flock get "home"]] call autotest_fnc_checkEqual;
    }],

    ["A neighbour that follows, and the limit in the air", {
        private _flock = autotest_frightFlock;
        private _perch = _flock get "homePosition";
        isNil {
            [_flock] call autotest_helper_fnc_frightReset;
            autotest_frightFree = [];
        };

        private _second = ["group", [300, 0, 0], 17.5] call autotest_helper_fnc_frightFlock;
        private _third = ["group", [420, 0, 0], 17.5] call autotest_helper_fnc_frightFlock;
        private _pair = ["pair", [200, 60, 0], 5] call autotest_helper_fnc_frightFlock;
        private _all = [_flock, _second, _third, _pair];
        ["the others know all four flocks", [{ _this findIf { !(_x get "isPublic") } < 0 }, 10, _all] call autotest_fnc_waitFor] call autotest_fnc_check;

        // every neighbour follows, so that the test knows what happens
        private _contagion = ([] call storm_fx_avifauna_fnc_getConfig) get "causes" get "contagion";
        _contagion set ["chance", 1];

        isNil { [_perch vectorAdd [-40, 0, 0], "suppressed"] call storm_fx_avifauna_fnc_disturb };
        ["only the flock next to the shot takes off at once", _all apply { (_x get "flight") isEqualTo [] }, [false, true, true, true]] call autotest_fnc_checkEqual;
        ["its neighbour follows a moment later", [{ (_this get "flight") isNotEqualTo [] }, 8, _second] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["and so does the pair next to it", [{ (_this get "flight") isNotEqualTo [] }, 8, _pair] call autotest_fnc_waitFor] call autotest_fnc_check;
        sleep 5;
        ["the one after that stays: it doesn't spread further", (_third get "flight"), []] call autotest_fnc_checkEqual;

        // one flock in the air at most
        _contagion set ["chance", 0];
        isNil {
            { [_x] call autotest_helper_fnc_frightReset } forEach _all;
            storm_fx_avifauna_set_airMax = 1;
            [_perch vectorAdd [-40, 0, 0], "suppressed"] call storm_fx_avifauna_fnc_disturb;
            [(_second get "homePosition") vectorAdd [40, 0, 0], "suppressed"] call storm_fx_avifauna_fnc_disturb;
            [(_pair get "homePosition") vectorAdd [0, 40, 0], "suppressed"] call storm_fx_avifauna_fnc_disturb;
        };
        ["a neighbour that doesn't follow gets uneasy", [_third get "flight", _third get "mood"], [[], "uneasy"]] call autotest_fnc_checkEqual;
        ["with a limit of one, the first flock is shown", [_flock get "isHidden", (_flock call autotest_helper_fnc_frightValue) isNotEqualTo []], [false, true]] call autotest_fnc_checkEqual;
        ["the second one flies without being shown: its plant falls silent", [(_second get "flight") isNotEqualTo [], _second get "isHidden", _second call autotest_helper_fnc_frightValue], [true, true, []]] call autotest_fnc_checkEqual;
        ["a pair always flies", [(_pair get "flight") isNotEqualTo [], _pair get "isHidden"], [true, false]] call autotest_fnc_checkEqual;

        isNil { [_second] call storm_fx_avifauna_fnc_land };
        ["after its flight the second one is there again", [{ _this get "isPublic" }, 10, _second] call autotest_fnc_waitFor] call autotest_fnc_check;

        storm_fx_avifauna_set_airMax = 3;
        isNil { { [_x] call autotest_helper_fnc_frightReset } forEach _all };
    }],

    ["A vehicle next to the plant", {
        private _flock = autotest_frightFlock;
        private _near = [[400, 0, 0], 17.5] call autotest_helper_fnc_frightPlant;
        isNil {
            [_flock] call autotest_helper_fnc_frightReset;
            autotest_frightFree = [];
        };

        private _vehicle = createVehicle ["B_Quadbike_01_F", (getPosATL (_flock get "home")) vectorAdd [12, 0, 0], [], 0, "NONE"];
        autotest_frightObjects pushBack _vehicle;
        sleep 6;
        ["a parked vehicle frightens nobody", _flock get "flight", []] call autotest_fnc_checkEqual;

        _vehicle engineOn true;
        ["with its engine on it startles the flock", [{ ((_this get "flight") param [0, ""]) isEqualTo "startle" }, 10, _flock] call autotest_fnc_waitFor, _flock get "flight"] call autotest_fnc_check;
        ["a running engine is the cause", isEngineOn _vehicle] call autotest_fnc_check;

        // a flight is ended by hand here, sooner than a real one would end
        private _rounds = [];
        isNil {
            autotest_frightFree = [_near];
            for "_i" from 1 to 3 do {
                _flock set ["timeReaction", 0];
                _flock set ["fright", [0, 0]];
                [_flock] call storm_fx_avifauna_fnc_land;
                _rounds pushBack ((_flock get "flight") param [0, ""]);
            };
        };
        ["still there when the flock wants to land: it circles on twice, then it is used to the vehicle and lands", _rounds, ["startle", "startle", ""]] call autotest_fnc_checkEqual;
        sleep 5;
        ["and stays in its plant next to the running engine", [_flock get "flight", (_flock get "habits") getOrDefault ["vehicle", 0]], [[], 3]] call autotest_fnc_checkEqual;

        // a bullet over this flock only, so the plant it gets doesn't depend on the other flocks
        isNil { [(_flock get "position") vectorAdd [0, -250, 0], "shot", [0, 1, 0]] call storm_fx_avifauna_fnc_disturb };
        ["a bullet that passes close ends that, and sends it to the plant the test offers", [count (_flock get "habits"), (_flock get "flight") param [0, ""], _flock get "place"], [0, "retreat", _near select 0]] call autotest_fnc_checkEqual;

        deleteVehicle _vehicle;
        isNil { [_flock] call autotest_helper_fnc_frightReset };
    }],

    ["The machine of the shooter", {
        private _flock = autotest_frightFlock;
        private _perch = _flock get "homePosition";
        private _far = _perch vectorAdd [0, 2000, 0];

        ["the first run made this machine listen", missionNamespace getVariable ["storm_fx_avifauna_isListening", false]] call autotest_fnc_check;
        ["CBA knows the handler for a shot from a vehicle", isClass (configFile >> "Extended_FiredMan_EventHandlers")] call autotest_fnc_check;

        private _uneasy = [];
        isNil {
            [_flock] call autotest_helper_fnc_frightReset;
            // on the side away from the other flocks
            _uneasy = [[_perch vectorAdd [-250, 0, 0], "shot"] call storm_fx_avifauna_fnc_report, _flock get "mood", [_perch vectorAdd [-250, 0, 0], "shot"] call storm_fx_avifauna_fnc_report];
        };
        ["a shot just out of the distance of a calm flock is sent at once, the next one isn't", _uneasy, [true, "uneasy", false]] call autotest_fnc_checkEqual;

        private _told = true;
        private _sent = [];
        private _heard = [];
        private _fright = 0;
        isNil {
            [_flock] call autotest_helper_fnc_frightReset;
            storm_fx_avifauna_heard = createHashMap;
            _told = [_far, "shot"] call storm_fx_avifauna_fnc_report;
            _heard = values storm_fx_avifauna_heard;
            _sent = [[] call storm_fx_avifauna_fnc_sendCells, [] call storm_fx_avifauna_fnc_sendCells, count storm_fx_avifauna_heard];
            _fright = [_far] call storm_fx_avifauna_fnc_getFright;
        };
        ["a shot that no flock notices isn't sent at once", _told, false] call autotest_fnc_checkEqual;
        ["its place is kept on this machine", _heard, [2]] call autotest_fnc_checkEqual;
        ["and sent with the next message, once", _sent, [true, false, 0]] call autotest_fnc_checkEqual;
        ["so the server knows the place", _fright toFixed 2, "2.00"] call autotest_fnc_checkEqual;

        isNil { _told = [_perch vectorAdd [50, 0, 0], "shot"] call storm_fx_avifauna_fnc_report };
        ["a shot next to a flock is sent at once", _told] call autotest_fnc_check;
        ["and the flock takes off", (_flock get "flight") isNotEqualTo [], _flock get "flight"] call autotest_fnc_check;

        // a shooter far away from every flock
        private _unit = (createGroup [west, true]) createUnit ["B_Soldier_F", (getPosATL player) vectorAdd [0, 1500, 0], [], 0, "NONE"];
        autotest_frightObjects pushBack _unit;
        // its bullets fly away from the player
        _unit setDir 0;
        _unit disableAI "MOVE";
        _unit disableAI "TARGET";
        _unit disableAI "AUTOTARGET";
        sleep 2;
        private _weapon = primaryWeapon _unit;
        private _shot = [_unit, _weapon, _weapon, "Single", "B_65x39_Caseless", "30Rnd_65x39_caseless_mag", objNull];

        isNil {
            [_flock] call autotest_helper_fnc_frightReset;
            storm_fx_avifauna_heard = createHashMap;
            _shot call storm_fx_avifauna_fnc_handleFired;
            _shot call storm_fx_avifauna_fnc_handleFired;
            _heard = values storm_fx_avifauna_heard;
        };
        ["a burst is one noise", _heard, [2]] call autotest_fnc_checkEqual;

        _unit addPrimaryWeaponItem "muzzle_snds_H";
        isNil {
            _unit setVariable ["storm_fx_avifauna_timeShot", -10];
            _shot call storm_fx_avifauna_fnc_handleFired;
            _heard = values storm_fx_avifauna_heard;
        };
        ["with a muzzle attachment a shot counts less", [(_unit weaponAccessories _weapon) select 0, _heard], ["muzzle_snds_H", [3]]] call autotest_fnc_checkEqual;

        _unit removePrimaryWeaponItem "muzzle_snds_H";
        isNil {
            _unit setVariable ["storm_fx_avifauna_timeShot", -10];
            storm_fx_avifauna_heard = createHashMap;
        };
        ["a real shot is heard", [{ _this forceWeaponFire [primaryWeapon _this, "Single"]; count storm_fx_avifauna_heard > 0 }, 15, _unit] call autotest_fnc_waitFor, magazines _unit] call autotest_fnc_check;

        deleteVehicle _unit;
        isNil {
            [] call storm_fx_avifauna_fnc_sendCells;
            [_flock] call autotest_helper_fnc_frightReset;
        };
    }],

    ["A storm", {
        private _flock = autotest_frightFlock;
        (date call BIS_fnc_sunriseSunsetTime) params ["_sunrise"];
        // a retreat for every flock of the suite: the storm sends them all
        private _retreats = [[900, -300, 0], [900, -100, 0], [900, 100, 0], [900, 300, 0]] apply { [_x, 17.5] call autotest_helper_fnc_frightPlant };

        private _rates = [];
        private _levels = [];
        isNil {
            [_flock] call autotest_helper_fnc_frightReset;
            autotest_frightFree = _retreats;

            ["avifaunaTest", "storm_fx_avifauna_Scare", 0.3] call storm_fx_avifauna_fnc_apply;
            _rates pushBack (([_sunrise + 3, 1, 0] call storm_fx_avifauna_fnc_getRate) toFixed 2);
            _levels pushBack ([_flock] call storm_fx_avifauna_fnc_getStorm);

            ["avifaunaTest", "", 0.7] call storm_fx_avifauna_fnc_update;
            _rates pushBack (([_sunrise + 3, 1, 0] call storm_fx_avifauna_fnc_getRate) toFixed 2);
            _levels pushBack ([_flock] call storm_fx_avifauna_fnc_getStorm);

            ["avifaunaTest", "", 1] call storm_fx_avifauna_fnc_update;
            _levels pushBack ([_flock] call storm_fx_avifauna_fnc_getStorm);

            ["avifaunaTest", "", 0.25] call storm_fx_avifauna_fnc_update;
            _levels pushBack ([_flock, true] call storm_fx_avifauna_fnc_getStorm);

            ["avifaunaTest", "", 0.3] call storm_fx_avifauna_fnc_update;
        };
        ["a weak storm makes the flocks call less, a strong one leaves a quarter", _rates, ["0.75", "0.25"]] call autotest_fnc_checkEqual;
        ["a weak storm leaves the flock where it is", _levels select 0, 0] call autotest_fnc_checkEqual;
        ["at 0.7 every flock is at its retreat at least", (_levels select 1) >= 3, _levels] call autotest_fnc_check;
        ["at full strength every flock is gone", _levels select 2, 4] call autotest_fnc_checkEqual;
        ["well below its limit a flock may come back", _levels select 3, 0] call autotest_fnc_checkEqual;

        sleep 5;
        ["in the weak storm the flock still sits at home", [_flock get "level", _flock get "flight"], [0, []]] call autotest_fnc_checkEqual;

        ["avifaunaTest", "", 0.69] call storm_fx_avifauna_fnc_update;
        ["a stronger one sends it to its retreat", [{ ((_this get "flight") param [0, ""]) isEqualTo "retreat" }, 10, _flock] call autotest_fnc_waitFor, _flock get "flight"] call autotest_fnc_check;
        isNil { [_flock] call storm_fx_avifauna_fnc_land };

        ["avifaunaTest", "", 1] call storm_fx_avifauna_fnc_update;
        ["the full storm drives it out of the area", [{ ((_this get "flight") param [0, ""]) isEqualTo "leave" }, 10, _flock] call autotest_fnc_waitFor, _flock get "flight"] call autotest_fnc_check;
        isNil {
            [_flock] call storm_fx_avifauna_fnc_land;
            _flock set ["fright", [0, 0]];
            storm_fx_avifauna_cells = createHashMap;
        };
        sleep 5;
        ["it stays away while the storm lasts, also when all is calm", [_flock get "level", _flock get "flight"], [4, []]] call autotest_fnc_checkEqual;

        ["avifaunaTest"] call storm_fx_avifauna_fnc_remove;
        ["the storm is over: nothing is left of it", count storm_fx_avifauna_storms, 0] call autotest_fnc_checkEqual;
        ["and the flock comes back", [{ ((_this get "flight") param [0, ""]) isEqualTo "arrive" }, 10, _flock] call autotest_fnc_waitFor, _flock get "flight"] call autotest_fnc_check;
        isNil { [_flock] call storm_fx_avifauna_fnc_land };

        // a storm with a premonition, like the meteor shower: the birds are gone before it shows
        private _early = [];
        isNil {
            [_flock] call autotest_helper_fnc_frightReset;
            ["avifaunaTest", "storm_fx_avifauna_Premonition", 0.005] call storm_fx_avifauna_fnc_apply;
            _early pushBack ([_flock] call storm_fx_avifauna_fnc_getStorm);
            ["avifaunaTest", "", 0.07] call storm_fx_avifauna_fnc_update;
            _early pushBack ([_flock] call storm_fx_avifauna_fnc_getStorm);
        };
        ["with a premonition a flock still sits in the first moment, and is to leave the area at 7 % of the storm", _early, [0, 4]] call autotest_fnc_checkEqual;
        ["so it flies off, out of the area and not to a retreat", [{ ((_this get "flight") param [0, ""]) isEqualTo "leave" }, 10, _flock] call autotest_fnc_waitFor, _flock get "flight"] call autotest_fnc_check;
        ["the meteor shower of the mod has it, the dense fog leaves the birds alone", [
            (["MeteorShower"] call storm_core_fnc_getStormSlots) getOrDefault ["avifauna", []],
            "avifauna" in (["DenseFog"] call storm_core_fnc_getStormSlots)
        ], [["avifauna", "storm_fx_avifauna_Premonition", 1], false]] call autotest_fnc_checkEqual;
        isNil {
            ["avifaunaTest"] call storm_fx_avifauna_fnc_remove;
            { [_y] call autotest_helper_fnc_frightReset } forEach storm_fx_avifauna_record;
        };
    }],

    ["An earthquake", {
        private _flock = autotest_frightFlock;
        private _retreats = [[-900, -300, 0], [-900, -100, 0], [-900, 100, 0], [-900, 300, 0]] apply { [_x, 17.5] call autotest_helper_fnc_frightPlant };

        private _patterns = [];
        private _sums = [];
        private _ids = [];
        isNil {
            { [_y] call autotest_helper_fnc_frightReset } forEach storm_fx_avifauna_record;
            autotest_frightFree = [];
            storm_fx_avifauna_quake = nil;

            // as the module of ZEN tells every player within its radius. This machine is a player and the server
            ["zen_common_earthquake", [0]] call CBA_fnc_localEvent;
            _patterns pushBack ((_flock get "flight") param [0, ""]);
            _sums pushBack ((_flock get "fright") select 0);

            // a second player, 30 m away, feels the same quake
            _ids = [(getPosASL player) vectorAdd [30, 0, 0], 0] call storm_fx_avifauna_fnc_quake;
            _sums pushBack ((_flock get "fright") select 0);
        };
        ["a weak quake lifts the flock, and it comes back", _patterns, ["startle"]] call autotest_fnc_checkEqual;
        ["a second player who feels the same quake adds nothing", [_sums, _ids], [[1, 1], []]] call autotest_fnc_checkEqual;

        private _strong = [];
        isNil {
            { [_y] call autotest_helper_fnc_frightReset } forEach storm_fx_avifauna_record;
            autotest_frightFree = _retreats;
            storm_fx_avifauna_quake = nil;

            // the strength as a bare number
            ["zen_common_earthquake", 2] call CBA_fnc_localEvent;
            _strong = [(_flock get "flight") param [0, ""], count (_flock get "habits")];

            { [_y] call autotest_helper_fnc_frightReset } forEach storm_fx_avifauna_record;
            storm_fx_avifauna_quake = nil;
        };
        ["a strong one sends it to a retreat", _strong, ["retreat", 0]] call autotest_fnc_checkEqual;

        private _far = [];
        isNil {
            storm_fx_avifauna_quake = nil;
            _far = [(getPosASL player) vectorAdd [0, 5000, 0], 3] call storm_fx_avifauna_fnc_quake;
            storm_fx_avifauna_quake = nil;
        };
        ["a quake that a player far away feels frightens no flock here", [_far, _flock get "flight"], [[], []]] call autotest_fnc_checkEqual;
    }],

    ["Lightning, and what a player hears", {
        private _flock = autotest_frightFlock;
        private _perch = _flock get "homePosition";
        private _name = format ["flock_%1", _flock get "id"];

        private _retreat = [[900, 300, 0], 17.5] call autotest_helper_fnc_frightPlant;
        isNil {
            [_flock] call autotest_helper_fnc_frightReset;
            autotest_frightFree = [_retreat];
            ["storm_core_noise", [_perch vectorAdd [300, 0, 0], "lightning"]] call CBA_fnc_localEvent;
        };
        ["lightning 300 m away sends the flock to a retreat", [(_flock get "flight") param [0, ""], _flock get "place"], ["retreat", _retreat select 0]] call autotest_fnc_checkEqual;

        private _value = _flock call autotest_helper_fnc_frightValue;
        ([_name, _value, true] call storm_fx_avifauna_fnc_showTakeOff) params [["_sentinel", ""], ["_wings", ""], ["_delay", -1]];
        ["one bird warns before a flock flees", fileExists _sentinel, _sentinel] call autotest_fnc_check;
        ["then the wings are heard", fileExists _wings, _wings] call autotest_fnc_check;
        ["a moment later", _delay >= 0 && { _delay <= 0.6 }, _delay] call autotest_fnc_check;

        private _home = +_value;
        _home set [6, ["home", _perch, _perch, CBA_missionTime, 10, 5]];
        ["no bird warns on the way home", ([_name, _home, true] call storm_fx_avifauna_fnc_showTakeOff) param [0, "none"], ""] call autotest_fnc_checkEqual;
        _home set [6, ["arrive", _perch, _perch, CBA_missionTime, 10, 5]];
        ["a flock that comes back from far away is not heard taking off", [_name, _home, true] call storm_fx_avifauna_fnc_showTakeOff, []] call autotest_fnc_checkEqual;

        // nothing is left
        isNil {
            { [_y, false] call storm_fx_avifauna_fnc_publish } forEach storm_fx_avifauna_record;
            { storm_fx_avifauna_record deleteAt _x } forEach keys storm_fx_avifauna_record;
            storm_fx_avifauna_cells = createHashMap;
            storm_fx_avifauna_retreats = createHashMap;
            storm_fx_avifauna_heard = createHashMap;
        };
        ["the other machines know no flock", count (allVariables storm_fx_avifauna_flocks select { (_x select [0, 6]) == "flock_" && { !isNil { storm_fx_avifauna_flocks getVariable _x } } }), 0] call autotest_fnc_checkEqual;

        storm_fx_avifauna_definition set ["findPlants", autotest_frightFind];
        (([] call storm_fx_avifauna_fnc_getConfig) get "causes" get "contagion") set ["chance", autotest_frightChance];
        autotest_frightChance = nil;
        { deleteVehicle _x } forEach autotest_frightObjects;
        autotest_frightObjects = nil;
        autotest_frightFree = nil;
        autotest_frightFind = nil;
        autotest_frightFlock = nil;
    }]
]
