/*
* Author: Zorn
* The crows of fx_avifauna that circle over a place or an object: the path, a circle of a script, a circle that follows its
* object, how it ends, a fright, removing it, a storm, the crows over the fallen, the crows over players who are down, the
* modules, the helper for Zeus, and the cleanup.
* The birds stay off, and the functions of the server are called by hand. Its own run every two seconds goes on, so what must
* not change in between happens within one frame. Invisible helipads stand in for the plants, and the test says which plants
* a flock finds. Civilians that the test creates stand in for the dead and for a player who is down: the player is never
* touched. Nothing here depends on the wind: no check looks at how long a flight takes.
* What a circle looks like is nothing a test can tell.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["avifaunaCircle"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

// a place on the ground, offset from the player: ASL
autotest_helper_fnc_aviCirclePlace = {
    params ["_offset"];
    private _place = (getPosASL player) vectorAdd _offset;
    _place set [2, (getTerrainHeightASL _place) max 0];
    _place
};

// a stand-in for a plant of a height, offset from the player: [plant, [where the birds sit ASL, height]]
autotest_helper_fnc_aviCirclePlant = {
    params ["_offset", "_height"];
    private _plant = createVehicle ["Land_HelipadEmpty_F", (getPosATL player) vectorAdd _offset, [], 0, "CAN_COLLIDE"];
    autotest_aviCircleObjects pushBack _plant;
    [_plant, [(getPosASL _plant) vectorAdd [0, 0, _height * 0.8], _height]]
};

// an object to circle over, offset from the player
autotest_helper_fnc_aviCircleObject = {
    params ["_offset"];
    private _object = createVehicle ["Land_HelipadEmpty_F", (getPosATL player) vectorAdd _offset, [], 0, "CAN_COLLIDE"];
    autotest_aviCircleObjects pushBack _object;
    _object
};

// civilians, offset from the player and 2 m apart, dead or alive
autotest_helper_fnc_aviCircleUnits = {
    params ["_offset", "_count", ["_isDead", true]];
    private _units = [];
    isNil {
        for "_i" from 1 to _count do {
            private _unit = (createGroup [civilian, true]) createUnit ["C_man_1", ((getPosATL player) vectorAdd _offset) vectorAdd [2 * _i, 0, 0], [], 0, "CAN_COLLIDE"];
            _unit disableAI "MOVE";
            if ( _isDead ) then { _unit setDamage 1 };
            _units pushBack _unit;
            autotest_aviCircleObjects pushBack _unit;
        };
    };
    _units
};

// a module like Eden or a Zeus creates it, with its attributes as variables. It doesn't run by itself: the test calls its function
autotest_helper_fnc_aviCircleModule = {
    params ["_class", "_position", ["_attributes", []]];
    private _module = objNull;
    // in one frame: the module framework goes on in the next one
    isNil {
        _module = (createGroup [sideLogic, true]) createUnit [_class, _position, [], 0, "CAN_COLLIDE"];
        _module setVariable ["BIS_fnc_initModules_disableAutoActivation", true];
        _module setPosATL _position;
        { _module setVariable _x } forEach _attributes;
    };
    autotest_aviCircleObjects pushBack _module;
    _module
};

// the flock that circles over an object or a place, or an empty hashmap
autotest_helper_fnc_aviCircleAt = {
    params ["_target"];
    private _flocks = [];
    isNil { _flocks = [_target] call storm_fx_avifauna_fnc_getCircles };
    _flocks param [0, createHashMap]
};

// the flock that goes with a module or another helper object, or an empty hashmap
autotest_helper_fnc_aviCircleOf = {
    params ["_helper"];
    ((values storm_fx_avifauna_record) select { _helper in (_x get "helpers") }) param [0, createHashMap]
};

// values of a flock, "?" for one it doesn't have: so a flock that is missing fails a check and not the script
autotest_helper_fnc_aviCircleFacts = {
    params ["_flock", "_keys"];
    _keys apply { _flock getOrDefault [_x, "?"] }
};

// values of the circle of a flock, "?" for one it doesn't have
autotest_helper_fnc_aviCircleData = {
    params ["_flock", "_keys"];
    private _circle = _flock getOrDefault ["circle", createHashMap];
    _keys apply { _circle getOrDefault [_x, "?"] }
};

// the pattern of the flight of a flock, "" if it sits
autotest_helper_fnc_aviCirclePattern = {
    params ["_flock"];
    (_flock getOrDefault ["flight", []]) param [0, ""]
};

// the flock has been on its ring for minutes. Call it within isNil
autotest_helper_fnc_aviCircleRing = {
    params ["_flock"];
    (_flock get "flight") set [3, CBA_missionTime - 400];
};

// where a flock is right now
autotest_helper_fnc_aviCircleNow = {
    params ["_flock"];
    [_flock get "position", _flock get "flight", _flock get "seed"] call storm_fx_avifauna_fnc_getPosition
};

// what the other machines know of a flock, empty if they don't know it
autotest_helper_fnc_aviCircleValue = {
    params ["_flock"];
    (missionNamespace getVariable ["storm_fx_avifauna_flocks", objNull]) getVariable [format ["flock_%1", _flock getOrDefault ["id", -1]], []]
};

// all flocks go at once, and no zone, no fright and no place of the fallen is left
autotest_helper_fnc_aviCircleClear = {
    isNil {
        { [_x] call storm_fx_avifauna_fnc_deleteFlock } forEach (values storm_fx_avifauna_record);
        storm_fx_avifauna_zones = [];
        storm_fx_avifauna_cells = createHashMap;
        storm_fx_avifauna_retreats = createHashMap;
        storm_fx_avifauna_fallen = [];
        autotest_aviCircleFree = [];
    };
};

[
    ["Config of the circles", {
        autotest_aviCircleObjects = [];

        // the plants a flock finds are those the test names
        autotest_aviCircleFind = storm_fx_avifauna_definition get "findPlants";
        autotest_aviCircleFree = [];
        storm_fx_avifauna_definition set ["findPlants", { +autotest_aviCircleFree }];

        // no flock takes its neighbour with it
        private _config = [] call storm_fx_avifauna_fnc_getConfig;
        private _contagion = _config get "causes" get "contagion";
        autotest_aviCircleChance = _contagion get "chance";
        _contagion set ["chance", 0];
        autotest_aviCircleFallen = +(_config get "fallen");
        autotest_aviCircleRadius = _config get "radius";
        autotest_aviCircleSettings = [storm_fx_avifauna_set_fallen, storm_fx_avifauna_set_mark, storm_fx_avifauna_set_airMax];

        ["condition: no flock", count storm_fx_avifauna_record, 0] call autotest_fnc_checkEqual;
        ["condition: no place had crows over its fallen", storm_fx_avifauna_fallen, []] call autotest_fnc_checkEqual;
        ["condition: the birds are off", ([] call storm_fx_avifauna_fnc_getValues) get "mode", 0] call autotest_fnc_checkEqual;

        private _circle = _config get "circle";
        ["a circle: 6 to 12 birds for 10 to 20 minutes", ["countmin", "countmax", "timemin", "timemax"] apply { _circle get _x }, [6, 12, 600, 1200]] call autotest_fnc_checkEqual;
        ["they come from beyond the 800 m up to which birds are shown", (_circle get "arrivedistance") > (_config get "species" get "crow" get "drawdistance")] call autotest_fnc_check;
        private _fallen = _config get "fallen";
        ["the fallen: 3 dead within 30 m, 5 minutes of quiet, 2 circles at most", ["count", "radius", "quiettime", "circlesmax"] apply { _fallen get _x }, [3, 30, 300, 2]] call autotest_fnc_checkEqual;
        ["both settings are there: the fallen on, marking off", [storm_fx_avifauna_set_fallen, storm_fx_avifauna_set_mark], [true, 0]] call autotest_fnc_checkEqual;

        private _units = (getArray (configFile >> "CfgPatches" >> "storm_fx_avifauna" >> "units")) apply { toLowerANSI _x };
        {
            _x params ["_name", "_isZeus"];
            private _class = configFile >> "CfgVehicles" >> _name;
            private _icon = getText (_class >> "icon");
            private _function = getText (_class >> "function");
            [_name + ": the class exists", isClass _class] call autotest_fnc_check;
            [_name + ": it is with the other modules of STORM", getText (_class >> "category"), "storm_modules"] call autotest_fnc_checkEqual;
            [_name + ": for Eden or for Zeus", [getNumber (_class >> "scope"), getNumber (_class >> "scopeCurator")], [[2, 0], [1, 2]] select _isZeus] call autotest_fnc_checkEqual;
            [_name + ": the icon exists", fileExists (_icon trim ["\", 1]), _icon] call autotest_fnc_check;
            [_name + ": has a name", getText (_class >> "displayName") isNotEqualTo ""] call autotest_fnc_check;
            [_name + ": its function exists", _function isNotEqualTo "" && { !isNil _function }, _function] call autotest_fnc_check;
            [_name + ": the addon lists it", (toLowerANSI _name) in _units] call autotest_fnc_check;
        } forEach [
            ["storm_fx_avifauna_Circle", false],
            ["storm_fx_avifauna_Circle_Zeus", true]
        ];
        ["the module of a Zeus goes with the unit it is placed on", getNumber (configFile >> "CfgVehicles" >> "storm_fx_avifauna_Circle_Zeus" >> "curatorCanAttach"), 1] call autotest_fnc_checkEqual;
        ["the module of Eden has its two attributes", ["Count", "Time"] apply { isClass (configFile >> "CfgVehicles" >> "storm_fx_avifauna_Circle" >> "Attributes" >> _x) }, [true, true]] call autotest_fnc_checkEqual;
    }],

    ["The path of a circle", {
        // high up, where no hill lifts it
        private _centre = (getPosASL player) vectorAdd [150, 0, 300];
        private _from = _centre vectorAdd [600, 200, 60];
        private _flight = ["circle", _from, _centre, 100, 1e6, 30];
        private _fnc_at = {
            params ["_time", ["_seed", 4], ["_path", _flight]];
            [_centre, _path, _seed, _time] call storm_fx_avifauna_fnc_getPosition
        };

        ["before it sets out it is where it comes from", [99] call _fnc_at, _from] call autotest_fnc_checkEqual;
        ["every machine gets the same place", [250] call _fnc_at, [250] call _fnc_at] call autotest_fnc_checkEqual;

        // 300 seconds in tenths: the way to the ring, where it meets it, and the ring
        private _stepMax = 0;
        private _last = [100] call _fnc_at;
        for "_step" from 1 to 3000 do {
            private _point = [100 + _step / 10] call _fnc_at;
            _stepMax = _stepMax max (_point distance _last);
            _last = _point;
        };
        ["no jump on the way, on the ring, or where they meet: at most 1.6 m in a tenth of a second", _stepMax <= 1.6, _stepMax] call autotest_fnc_check;

        private _near = 1e6;
        private _far = 0;
        private _low = 1e6;
        private _high = 0;
        for "_time" from 300 to 500 do {
            private _point = [_time] call _fnc_at;
            private _distance = _point distance2D _centre;
            private _height = (_point select 2) - (_centre select 2);
            _near = _near min _distance;
            _far = _far max _distance;
            _low = _low min _height;
            _high = _high max _height;
        };
        ["on the ring it stays 20 to 55 m from the centre", _near >= 20 && { _far <= 55 }, [_near, _far]] call autotest_fnc_check;
        ["and 25 to 35 m above it", _low >= 25 && { _high <= 35 }, [_low, _high]] call autotest_fnc_check;
        ["it is no perfect ring", _far - _near > 3 && { _high - _low > 2 }, [_near, _far, _low, _high]] call autotest_fnc_check;

        // seen from above: to the left is against the clock
        private _fnc_isLeft = {
            params ["_seed"];
            private _first = ([400, _seed] call _fnc_at) vectorDiff _centre;
            private _second = ([401, _seed] call _fnc_at) vectorDiff _centre;
            ((_first vectorCrossProduct _second) select 2) > 0
        };
        ["one flock circles with the clock and the next one against it", [[4] call _fnc_isLeft, [5] call _fnc_isLeft], [false, true]] call autotest_fnc_checkEqual;

        private _inside = ["circle", _centre vectorAdd [5, 0, 30], _centre, 100, 1e6, 30];
        private _distance = ([160, 4, _inside] call _fnc_at) distance2D _centre;
        ["from inside the ring it gets onto it", _distance >= 20 && { _distance <= 55 }, _distance] call autotest_fnc_check;
    }],

    ["A circle of a script", {
        private _place = [[180, 60, 0]] call autotest_helper_fnc_aviCirclePlace;
        private _flock = createHashMap;
        private _time = 0;
        isNil {
            _time = CBA_missionTime;
            _flock = [_place, 8, 120] call storm_fx_avifauna_fnc_addCircle;
        };
        ["the server gets the flock back", count _flock > 0] call autotest_fnc_check;
        ["a group of 8 that is kept like the flock of a bird tree, and calls a lot", [_flock, ["kind", "count", "isFixed", "level", "mood"]] call autotest_helper_fnc_aviCircleFacts, ["group", 8, true, 0, "uneasy"]] call autotest_fnc_checkEqual;

        private _flight = _flock getOrDefault ["flight", []];
        ["its flight is a circle around the place, and doesn't end by itself", [_flight param [0, ""], _flight param [2, []], _flight param [4, 0]], ["circle", _place, 1e6]] call autotest_fnc_checkEqual;
        private _from = _flight param [1, [0, 0, 0]];
        ["the crows come from more than a kilometre away, high up", [_from distance2D _place > 1000, (_from select 2) - ((getTerrainHeightASL _from) max 0) >= 85], [true, true]] call autotest_fnc_checkEqual;
        private _height = _flight param [5, 0];
        ["they circle 25 to 45 m above the place", _height >= 25 && { _height <= 45 }, _height] call autotest_fnc_check;
        ["the circle ends after the seconds of the call, and is that of a script", ([_flock, ["timeEnd", "cause", "target"]] call autotest_helper_fnc_aviCircleData) apply { if ( _x isEqualType 0 ) then { round (_x - _time) } else { _x } }, [120, "script", _place]] call autotest_fnc_checkEqual;
        ["the other machines know the flight", ([_flock] call autotest_helper_fnc_aviCircleValue) param [6, []], _flight] call autotest_fnc_checkEqual;
        ["the place is its home while it circles", (_flock getOrDefault ["home", [0, 0, 0]]) distance _place < 0.01] call autotest_fnc_check;

        // again, one metre beside it
        private _second = createHashMap;
        isNil { _second = [_place vectorAdd [1, 1, 0], 0, -1] call storm_fx_avifauna_fnc_addCircle };
        ["called again for the same place, the same crows go on", [_second getOrDefault ["id", -1], count storm_fx_avifauna_record], [_flock getOrDefault ["id", -2], 1]] call autotest_fnc_checkEqual;
        ["with the new time: until they are removed", [_flock, ["timeEnd"]] call autotest_helper_fnc_aviCircleData, [-1]] call autotest_fnc_checkEqual;
        ["and as many as before", _flock getOrDefault ["count", 0], 8] call autotest_fnc_checkEqual;

        private _third = createHashMap;
        isNil { _third = [[[180, 160, 0]] call autotest_helper_fnc_aviCirclePlace] call storm_fx_avifauna_fnc_addCircle };
        private _count = _third getOrDefault ["count", 0];
        private _left = ([_third, ["timeEnd"]] call autotest_helper_fnc_aviCircleData) select 0;
        ["without numbers: 6 to 12 birds", _count >= 6 && { _count <= 12 }, _count] call autotest_fnc_check;
        ["for 10 to 20 minutes", _left isEqualType 0 && { _left - CBA_missionTime > 590 } && { _left - CBA_missionTime <= 1200 }, _left] call autotest_fnc_check;
        ["another place has its own crows", count storm_fx_avifauna_record, 2] call autotest_fnc_checkEqual;

        private _empty = "?";
        isNil { _empty = [objNull] call storm_fx_avifauna_fnc_addCircle };
        ["without an object and without a place nothing circles", [count _empty, count storm_fx_avifauna_record], [0, 2]] call autotest_fnc_checkEqual;

        // a group takes off next to the crows that circle, and only one flock may fly
        private _plant = [[100, 0, 0], 17.5] call autotest_helper_fnc_aviCirclePlant;
        private _isHidden = "?";
        isNil {
            storm_fx_avifauna_set_airMax = 1;
            [_flock] call autotest_helper_fnc_aviCircleRing;
            private _other = ["group", _plant select 0, _plant select 1, true] call storm_fx_avifauna_fnc_addFlock;
            [_other] call storm_fx_avifauna_fnc_publish;
            [_other, 1, nil, false] call storm_fx_avifauna_fnc_takeOff;
            _isHidden = _other get "isHidden";
            [_other] call storm_fx_avifauna_fnc_deleteFlock;
            storm_fx_avifauna_set_airMax = autotest_aviCircleSettings select 2;
        };
        ["the crows of a circle don't count for 'Flocks in the air at most'", _isHidden, false] call autotest_fnc_checkEqual;

        call autotest_helper_fnc_aviCircleClear;
    }],

    ["A circle follows its object", {
        private _object = [[200, 0, 0]] call autotest_helper_fnc_aviCircleObject;
        private _flock = createHashMap;
        private _results = [];
        isNil {
            _flock = [_object, 6, -1] call storm_fx_avifauna_fnc_addCircle;
            [_flock] call autotest_helper_fnc_aviCircleRing;
            private _circle = _flock get "circle";
            private _first = +(_flock get "flight");
            _results pushBack [_flock get "count", _circle get "timeEnd", (_circle get "target") isEqualTo _object, (_first select 2) distance (getPosASL _object) < 0.01];

            // 10 m, and the last flight was long ago
            _object setPosATL ((getPosATL _object) vectorAdd [10, 0, 0]);
            _circle set ["timeSent", 0];
            [_flock] call storm_fx_avifauna_fnc_updateCircle;
            _results pushBack ((_flock get "flight") isEqualTo _first);

            // 40 m more, but the last flight was sent just now
            _object setPosATL ((getPosATL _object) vectorAdd [40, 0, 0]);
            _circle set ["timeSent", CBA_missionTime];
            [_flock] call storm_fx_avifauna_fnc_updateCircle;
            _results pushBack ((_flock get "flight") isEqualTo _first);

            // 11 seconds later
            _circle set ["timeSent", CBA_missionTime - 11];
            private _where = [_flock] call autotest_helper_fnc_aviCircleNow;
            [_flock] call storm_fx_avifauna_fnc_updateCircle;
            private _flight = _flock get "flight";
            _results pushBack [
                _flight select 0,
                (_flight select 1) distance _where < 0.01,
                (_flight select 2) distance (getPosASL _object) < 0.01,
                (_flock get "home") distance (getPosASL _object) < 0.01,
                (([_flock] call autotest_helper_fnc_aviCircleValue) param [6, []]) isEqualTo _flight,
                "circle" in _flock
            ];
        };
        ["6 crows circle over the object until they are removed", _results param [0, []], [6, -1, true, true]] call autotest_fnc_checkEqual;
        ["the object moves 10 m: the circle stays", _results param [1, "?"], true] call autotest_fnc_checkEqual;
        ["it moves on, but the last flight is too new: the circle stays", _results param [2, "?"], true] call autotest_fnc_checkEqual;
        ["later the crows fly from where they are to a circle around where the object is now, and every machine knows", _results param [3, []], ["circle", true, true, true, true, true]] call autotest_fnc_checkEqual;

        deleteVehicle _object;
        ["when its object is gone, the circle is over", [{ params ["_flock"]; !("circle" in _flock) }, 8, [_flock]] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["without a plant the crows leave the area for good", [[_flock] call autotest_helper_fnc_aviCirclePattern, _flock getOrDefault ["isRemoved", "?"]], ["leave", true]] call autotest_fnc_checkEqual;

        call autotest_helper_fnc_aviCircleClear;
    }],

    ["The end of a circle", {
        private _place = [[160, -80, 0]] call autotest_helper_fnc_aviCirclePlace;
        private _plant = [[260, -80, 0], 17.5] call autotest_helper_fnc_aviCirclePlant;

        private _first = [];
        private _value = [];
        private _second = [];
        isNil {
            autotest_aviCircleFree = [_plant];
            private _flock = [_place, 7, 60] call storm_fx_avifauna_fnc_addCircle;
            [_flock] call autotest_helper_fnc_aviCircleRing;
            private _where = [_flock] call autotest_helper_fnc_aviCircleNow;
            (_flock get "circle") set ["timeEnd", CBA_missionTime - 1];
            [_flock] call storm_fx_avifauna_fnc_updateCircle;
            private _flight = _flock get "flight";
            _first = [
                "circle" in _flock,
                _flight param [0, ""],
                (_flight param [1, [0, 0, 0]]) distance _where < 0.01,
                (_flock get "home") isEqualTo (_plant select 0),
                (_flock get "homePosition") isEqualTo ((_plant select 1) select 0),
                _flock get "level",
                _flock get "isFixed",
                _flock getOrDefault ["isSettling", false],
                _flock get "isRemoved"
            ];
            _value = [_flock] call autotest_helper_fnc_aviCircleValue;

            [_flock] call storm_fx_avifauna_fnc_land;
            _second = [
                _flock get "flight",
                _flock get "isFixed",
                "isSettling" in _flock,
                (_flock get "position") isEqualTo ((_plant select 1) select 0),
                (_flock get "id") in storm_fx_avifauna_record,
                _flock get "count",
                _flock get "kind"
            ];
            [_flock] call storm_fx_avifauna_fnc_deleteFlock;
            autotest_aviCircleFree = [];
        };
        ["its time is over: the crows fly calmly from where they are to a plant, which is their home, and are kept until they are there", _first, [false, "move", true, true, true, 0, true, true, false]] call autotest_fnc_checkEqual;
        ["every machine knows the flight", [_value param [4, ""], (_value param [6, []]) param [0, ""]], ["flight", "move"]] call autotest_fnc_checkEqual;
        ["landed, they are a flock like any other: 7 crows of a group in their plant", _second, [[], false, false, true, true, 7, "group"]] call autotest_fnc_checkEqual;

        private _third = [];
        private _flock = createHashMap;
        isNil {
            _flock = [_place, 7, 60] call storm_fx_avifauna_fnc_addCircle;
            [_flock] call autotest_helper_fnc_aviCircleRing;
            (_flock get "circle") set ["timeEnd", CBA_missionTime - 1];
            [_flock] call storm_fx_avifauna_fnc_updateCircle;
            _third = ["circle" in _flock, [_flock] call autotest_helper_fnc_aviCirclePattern, _flock get "isRemoved"];
            [_flock] call storm_fx_avifauna_fnc_land;
            _third pushBack (_flock get "isPublic");
        };
        ["without a plant they leave the area, and the other machines forget them when they are gone", _third, [false, "leave", true, false]] call autotest_fnc_checkEqual;
        ["and then nothing is left of them", [{ params ["_flock"]; !((_flock get "id") in storm_fx_avifauna_record) }, 8, [_flock]] call autotest_fnc_waitFor] call autotest_fnc_check;

        call autotest_helper_fnc_aviCircleClear;
    }],

    ["A fright, a storm, and removing a circle", {
        private _place = [[160, -80, 0]] call autotest_helper_fnc_aviCirclePlace;
        private _plant = [[260, -80, 0], 17.5] call autotest_helper_fnc_aviCirclePlant;
        private _object = [[120, 120, 0]] call autotest_helper_fnc_aviCircleObject;

        private _results = [];
        isNil {
            // a shot that would only startle a flock in its plant
            autotest_aviCircleFree = [_plant];
            private _flock = [_place, 6, -1] call storm_fx_avifauna_fnc_addCircle;
            [_flock] call autotest_helper_fnc_aviCircleRing;
            private _where = [_flock] call autotest_helper_fnc_aviCircleNow;
            private _level = [_flock, 1, _where vectorAdd [30, 0, -20], "shot"] call storm_fx_avifauna_fnc_frighten;
            _results pushBack [_level > 0, "circle" in _flock, [_flock] call autotest_helper_fnc_aviCirclePattern, (_flock get "home") isEqualTo (_plant select 0), _flock get "level", _flock get "isRemoved"];
            [_flock] call storm_fx_avifauna_fnc_deleteFlock;

            // an explosion, and no plant
            autotest_aviCircleFree = [];
            _flock = [_place, 6, -1] call storm_fx_avifauna_fnc_addCircle;
            [_flock] call autotest_helper_fnc_aviCircleRing;
            [_flock, 4, ([_flock] call autotest_helper_fnc_aviCircleNow) vectorAdd [30, 0, -20], "explosion"] call storm_fx_avifauna_fnc_frighten;
            _results pushBack ["circle" in _flock, [_flock] call autotest_helper_fnc_aviCirclePattern, _flock get "isRemoved"];
            [_flock] call storm_fx_avifauna_fnc_deleteFlock;

            // a storm that every flock flees from, with a plant to flee to
            autotest_aviCircleFree = [_plant];
            _flock = [_place, 6, -1] call storm_fx_avifauna_fnc_addCircle;
            [_flock] call autotest_helper_fnc_aviCircleRing;
            [_flock] call storm_fx_avifauna_fnc_updateCircle;
            private _before = "circle" in _flock;
            storm_fx_avifauna_storms set ["autotest", ["", createHashMapFromArray [
                ["leavemin", 5], ["leavemax", 5], ["retreatmin", 0], ["retreatmax", 0], ["returnshare", 1], ["quietfrom", 0], ["quietrate", 1]
            ], 1]];
            [_flock] call storm_fx_avifauna_fnc_updateCircle;
            storm_fx_avifauna_storms deleteAt "autotest";
            _results pushBack [_before, "circle" in _flock, [_flock] call autotest_helper_fnc_aviCirclePattern, _flock get "isRemoved"];
            [_flock] call storm_fx_avifauna_fnc_deleteFlock;
            autotest_aviCircleFree = [];

            // removed, by letting them fly to a plant
            autotest_aviCircleFree = [_plant];
            _flock = [_place, 6, -1] call storm_fx_avifauna_fnc_addCircle;
            [_flock] call autotest_helper_fnc_aviCircleRing;
            [_place vectorAdd [10, 0, 0]] call storm_fx_avifauna_fnc_removeCircle;
            private _stays = "circle" in _flock;
            [_place] call storm_fx_avifauna_fnc_removeCircle;
            _results pushBack [_stays, "circle" in _flock, [_flock] call autotest_helper_fnc_aviCirclePattern, (_flock get "id") in storm_fx_avifauna_record];
            [_flock] call storm_fx_avifauna_fnc_deleteFlock;
            autotest_aviCircleFree = [];

            // removed at once, over an object
            _flock = [_object, 6, -1] call storm_fx_avifauna_fnc_addCircle;
            [_object, true] call storm_fx_avifauna_fnc_removeCircle;
            _results pushBack [(_flock get "id") in storm_fx_avifauna_record, ([_flock] call autotest_helper_fnc_aviCircleValue) isEqualTo []];

            // the module that removes flocks lets them fly away like every flock
            _flock = [_place, 6, -1] call storm_fx_avifauna_fnc_addCircle;
            [_flock] call autotest_helper_fnc_aviCircleRing;
            private _count = [_place, 300, false] call storm_fx_avifauna_fnc_removeFlocks;
            _results pushBack [_count, "circle" in _flock, [_flock] call autotest_helper_fnc_aviCirclePattern, _flock get "isRemoved"];
            [_flock] call storm_fx_avifauna_fnc_deleteFlock;

            // the flock nearest to a place is scared away, as the module of a Zeus does it
            autotest_aviCircleFree = [_plant];
            _flock = [_place, 6, -1] call storm_fx_avifauna_fnc_addCircle;
            [_flock] call autotest_helper_fnc_aviCircleRing;
            private _isScared = [[_flock] call autotest_helper_fnc_aviCircleNow, 100] call storm_fx_avifauna_fnc_scare;
            _results pushBack [_isScared, "circle" in _flock, [_flock] call autotest_helper_fnc_aviCirclePattern];
            [_flock] call storm_fx_avifauna_fnc_deleteFlock;
            autotest_aviCircleFree = [];

            // a bird tree can stand in a zone without birds, and so can a circle
            storm_fx_avifauna_zones pushBack [_place, 100, -1, []];
            _flock = [_place, 6, -1] call storm_fx_avifauna_fnc_addCircle;
            _results pushBack (count _flock > 0);
            [_flock] call storm_fx_avifauna_fnc_deleteFlock;
            storm_fx_avifauna_zones = [];

            // a vehicle below them, an aircraft, and a flock that takes off next to them
            autotest_aviCircleFree = [_plant];
            _flock = [_place, 6, -1] call storm_fx_avifauna_fnc_addCircle;
            [_flock] call autotest_helper_fnc_aviCircleRing;
            private _spot = [_flock] call autotest_helper_fnc_aviCircleNow;
            private _levels = ["vehicle", "aircraft", "contagion"] apply { [_flock, 4, _spot vectorAdd [30, 0, -20], _x] call storm_fx_avifauna_fnc_frighten };
            _results pushBack [_levels, "circle" in _flock, [_flock] call autotest_helper_fnc_aviCirclePattern];
            [_flock] call storm_fx_avifauna_fnc_deleteFlock;
            autotest_aviCircleFree = [];
        };
        ["a shot: the crows are never only startled. They flee to a plant, which is their home from then on", _results param [0, []], [true, false, "nearby", true, 0, false]] call autotest_fnc_checkEqual;
        ["an explosion and no plant: they leave for good", _results param [1, []], [false, "leave", true]] call autotest_fnc_checkEqual;
        ["a storm that every flock flees from: the crows leave for good, even with a plant nearby", _results param [2, []], [true, false, "leave", true]] call autotest_fnc_checkEqual;
        ["removed: not from 10 m beside the place, but at the place, and the crows fly to a plant", _results param [3, []], [true, false, "move", true]] call autotest_fnc_checkEqual;
        ["removed at once: nothing is left, for no machine", _results param [4, []], [false, true]] call autotest_fnc_checkEqual;
        ["removing the flocks of an area takes the crows of a circle with it", _results param [5, []], [1, false, "leave", true]] call autotest_fnc_checkEqual;
        ["scaring the flock nearest to a place works on crows that circle", _results param [6, []], [true, false, "nearby"]] call autotest_fnc_checkEqual;
        ["a script can let crows circle in a zone without birds", _results param [7, "?"], true] call autotest_fnc_checkEqual;
        ["a vehicle, an aircraft and a neighbour flock that takes off change nothing for crows that circle", _results param [8, []], [[0, 0, 0], true, "circle"]] call autotest_fnc_checkEqual;

        call autotest_helper_fnc_aviCircleClear;
    }],

    ["Crows over the fallen", {
        // the dead of other tests don't count here
        isNil { { _x setVariable ["storm_fx_avifauna_isCounted", true] } forEach allDeadMen };

        private _bodies = [[150, 120, 0], 3] call autotest_helper_fnc_aviCircleUnits;
        ["condition: three dead", [{ (_this - allDeadMen) isEqualTo [] }, 5, _bodies] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _middle = [0, 0, 0];
        { _middle = _middle vectorAdd getPosASL _x } forEach _bodies;
        _middle = _middle vectorMultiply (1 / 3);

        private _config = [] call storm_fx_avifauna_fnc_getConfig;
        private _fallen = _config get "fallen";
        private _size = _config get "cellsize";
        private _results = [];
        private _facts = [];
        isNil {
            // they just died
            _results pushBack ([1] call storm_fx_avifauna_fnc_updateFallen);
            { _x setVariable ["storm_fx_avifauna_timeDead", CBA_missionTime - 301] } forEach _bodies;

            storm_fx_avifauna_set_fallen = false;
            _results pushBack ([1] call storm_fx_avifauna_fnc_updateFallen);
            storm_fx_avifauna_set_fallen = true;

            // by night
            _results pushBack ([0] call storm_fx_avifauna_fnc_updateFallen);

            // a shot in their cell a minute ago
            storm_fx_avifauna_cells set [[floor ((_middle select 0) / _size), floor ((_middle select 1) / _size)], [2, CBA_missionTime - 60]];
            _results pushBack ([1] call storm_fx_avifauna_fnc_updateFallen);
            storm_fx_avifauna_cells = createHashMap;

            // a zone without birds
            storm_fx_avifauna_zones pushBack [_middle, 50, -1, []];
            _results pushBack ([1] call storm_fx_avifauna_fnc_updateFallen);
            storm_fx_avifauna_zones = [];

            // no player within reach
            _config set ["radius", 1];
            _results pushBack ([1] call storm_fx_avifauna_fnc_updateFallen);
            _config set ["radius", autotest_aviCircleRadius];

            // as many circles as there may be
            _fallen set ["circlesmax", 0];
            _results pushBack ([1] call storm_fx_avifauna_fnc_updateFallen);
            _fallen set ["circlesmax", 2];

            // a storm that birds flee from is on
            storm_fx_avifauna_storms set ["autotest", ["", createHashMap, 0.1]];
            _results pushBack ([1] call storm_fx_avifauna_fnc_updateFallen);
            storm_fx_avifauna_storms deleteAt "autotest";

            _results pushBack ([1] call storm_fx_avifauna_fnc_updateFallen);
            private _flock = ([_middle] call storm_fx_avifauna_fnc_getCircles) param [0, createHashMap];
            private _count = _flock getOrDefault ["count", 0];
            private _left = (([_flock, ["timeEnd"]] call autotest_helper_fnc_aviCircleData) select 0) - CBA_missionTime;
            _facts = [
                count storm_fx_avifauna_record,
                ([_flock, ["cause"]] call autotest_helper_fnc_aviCircleData) select 0,
                _count >= 6 && { _count <= 12 },
                _left > 590 && { _left <= 1200 },
                _bodies findIf { !(_x getVariable ["storm_fx_avifauna_isCounted", false]) },
                count storm_fx_avifauna_fallen
            ];

            // every body once
            _results pushBack ([1] call storm_fx_avifauna_fnc_updateFallen);
            if ( count _flock > 0 ) then { [_flock] call storm_fx_avifauna_fnc_deleteFlock };
        };
        ["no crows: the dead just died, the setting is off, it is night, a shot fell a minute ago, a zone without birds, no player near, enough circles already, a storm", _results select [0, 8], [false, false, false, false, false, false, false, false]] call autotest_fnc_checkEqual;
        ["otherwise crows are sent", _results param [8, "?"], true] call autotest_fnc_checkEqual;
        ["one circle over the middle of the dead, for the fallen, 6 to 12 birds for 10 to 20 minutes. The dead are counted and the place is remembered", _facts, [1, "fallen", true, true, -1, 1]] call autotest_fnc_checkEqual;
        ["the same dead bring no second circle", _results param [9, "?"], false] call autotest_fnc_checkEqual;

        // three more at the same place
        private _more = [[150, 126, 0], 3] call autotest_helper_fnc_aviCircleUnits;
        ["condition: three more dead", [{ (_this - allDeadMen) isEqualTo [] }, 5, _more] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _again = [];
        isNil {
            { _x setVariable ["storm_fx_avifauna_timeDead", CBA_missionTime - 301] } forEach _more;
            _again = [[1] call storm_fx_avifauna_fnc_updateFallen, _more findIf { !(_x getVariable ["storm_fx_avifauna_isCounted", false]) }, count storm_fx_avifauna_record];
        };
        ["a place has its crows once: new dead there bring none, and are not looked at again", _again, [false, -1, 0]] call autotest_fnc_checkEqual;

        // somewhere else: two, then a third
        private _two = [[-150, 150, 0], 2] call autotest_helper_fnc_aviCircleUnits;
        ["condition: two dead somewhere else", [{ (_this - allDeadMen) isEqualTo [] }, 5, _two] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _isSent = "?";
        isNil {
            { _x setVariable ["storm_fx_avifauna_timeDead", CBA_missionTime - 301] } forEach _two;
            _isSent = [1] call storm_fx_avifauna_fnc_updateFallen;
        };
        ["two dead are not enough", _isSent, false] call autotest_fnc_checkEqual;

        private _third = [[-150, 156, 0], 1] call autotest_helper_fnc_aviCircleUnits;
        ["condition: a third one", [{ (_this - allDeadMen) isEqualTo [] }, 5, _third] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _last = [];
        isNil {
            _last pushBack ([1] call storm_fx_avifauna_fnc_updateFallen);
            { _x setVariable ["storm_fx_avifauna_timeDead", CBA_missionTime - 301] } forEach _third;
            _last pushBack ([1] call storm_fx_avifauna_fnc_updateFallen);
            _last pushBack (count storm_fx_avifauna_fallen);
        };
        ["with a third one that has been dead for 5 minutes too, crows come: the second place", _last, [false, true, 2]] call autotest_fnc_checkEqual;

        call autotest_helper_fnc_aviCircleClear;
    }],

    ["Crows over players who are down", {
        // a civilian stands in for a player: the function takes the units of the players
        private _unit = ([[120, -80, 0], 1, false] call autotest_helper_fnc_aviCircleUnits) param [0, objNull];
        ["condition: a unit that is alive", alive _unit] call autotest_fnc_check;

        private _results = [];
        isNil {
            private _fnc_count = { count ([_unit] call storm_fx_avifauna_fnc_getCircles) };
            private _fnc_run = { [true, 1, [_unit]] call storm_fx_avifauna_fnc_updateMarks };
            // up, down, and down for longer than the delay
            private _fnc_down = {
                _unit setVariable ["ACE_isUnconscious", false];
                call _fnc_run;
                _unit setVariable ["ACE_isUnconscious", true];
                call _fnc_run;
                _unit setVariable ["storm_fx_avifauna_timeDown", CBA_missionTime - 61];
                call _fnc_run;
            };
            private _fnc_clear = { { [_x] call storm_fx_avifauna_fnc_deleteFlock } forEach (values storm_fx_avifauna_record) };

            // the setting is off
            storm_fx_avifauna_set_mark = 0;
            call _fnc_down;
            _results pushBack [call _fnc_count, _unit getVariable ["storm_fx_avifauna_isPlayer", false]];

            storm_fx_avifauna_set_mark = 1;
            _unit setVariable ["ACE_isUnconscious", false];
            call _fnc_run;
            _results pushBack [call _fnc_count, _unit getVariable ["storm_fx_avifauna_isPlayer", false]];

            // just went down
            _unit setVariable ["ACE_isUnconscious", true];
            call _fnc_run;
            _results pushBack (call _fnc_count);

            _unit setVariable ["storm_fx_avifauna_timeDown", CBA_missionTime - 61];
            call _fnc_run;
            private _flock = ([_unit] call storm_fx_avifauna_fnc_getCircles) param [0, createHashMap];
            _results pushBack [call _fnc_count, [_flock, ["cause", "timeEnd"]] call autotest_helper_fnc_aviCircleData, count storm_fx_avifauna_record];

            // a shot drove them away: they don't come again while the player is down
            [_flock] call storm_fx_avifauna_fnc_deleteFlock;
            call _fnc_run;
            _results pushBack (call _fnc_count);

            // up again
            call _fnc_down;
            _flock = ([_unit] call storm_fx_avifauna_fnc_getCircles) param [0, createHashMap];
            private _before = call _fnc_count;
            _unit setVariable ["ACE_isUnconscious", false];
            call _fnc_run;
            _results pushBack [_before, call _fnc_count, "circle" in _flock];
            call _fnc_clear;

            // by night, and with the birds off
            call _fnc_down;
            _before = call _fnc_count;
            [true, 0, [_unit]] call storm_fx_avifauna_fnc_updateMarks;
            private _night = call _fnc_count;
            call _fnc_clear;
            call _fnc_down;
            [false, 1, [_unit]] call storm_fx_avifauna_fnc_updateMarks;
            _results pushBack [_before, _night, call _fnc_count];
            call _fnc_clear;

            // in a zone without birds
            storm_fx_avifauna_zones pushBack [getPosASL _unit, 50, -1, []];
            call _fnc_down;
            _results pushBack (call _fnc_count);
            storm_fx_avifauna_zones = [];

            // in a storm, and when it is over
            storm_fx_avifauna_storms set ["autotest", ["", createHashMap, 0.1]];
            call _fnc_down;
            _before = call _fnc_count;
            storm_fx_avifauna_storms deleteAt "autotest";
            call _fnc_run;
            _results pushBack [_before, call _fnc_count];
            call _fnc_clear;

            // the player dies under the crows, and only the unconscious are marked
            call _fnc_down;
            _before = call _fnc_count;
            _unit setDamage 1;
            call _fnc_run;
            _results pushBack [_before, alive _unit, call _fnc_count];
            call _fnc_clear;
        };
        ["the setting is off: no crows, and the unit isn't marked as that of a player", _results param [0, []], [0, false]] call autotest_fnc_checkEqual;
        ["a player who is up: no crows, but the server knows the unit as that of a player", _results param [1, []], [0, true]] call autotest_fnc_checkEqual;
        ["just went down: no crows yet", _results param [2, "?"], 0] call autotest_fnc_checkEqual;
        ["down for a minute: crows circle over the player, for marking, until the player is up", _results param [3, []], [1, ["mark", -1], 1]] call autotest_fnc_checkEqual;
        ["crows that were driven away don't come again", _results param [4, "?"], 0] call autotest_fnc_checkEqual;
        ["the player is up again: the circle is over. And down again, crows come again", _results param [5, []], [1, 0, false]] call autotest_fnc_checkEqual;
        ["by night and with the birds off the circle ends", _results param [6, []], [1, 0, 0]] call autotest_fnc_checkEqual;
        ["no crows in a zone without birds", _results param [7, "?"], 0] call autotest_fnc_checkEqual;
        ["no crows while a storm is on, but when it is over", _results param [8, []], [0, 1]] call autotest_fnc_checkEqual;
        ["the player dies: with 'the unconscious' the circle ends", _results param [9, []], [1, false, 0]] call autotest_fnc_checkEqual;

        // the body of a player
        ["condition: the unit is one of the dead", [{ _this in allDeadMen }, 5, _unit] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _dead = [];
        isNil {
            storm_fx_avifauna_set_mark = 2;
            private _fnc_count = { count ([_unit] call storm_fx_avifauna_fnc_getCircles) };
            [true, 1, []] call storm_fx_avifauna_fnc_updateMarks;
            _dead pushBack (call _fnc_count);
            _unit setVariable ["storm_fx_avifauna_timeDead", CBA_missionTime - 61];
            [true, 1, []] call storm_fx_avifauna_fnc_updateMarks;
            private _flock = ([_unit] call storm_fx_avifauna_fnc_getCircles) param [0, createHashMap];
            private _left = (([_flock, ["timeEnd"]] call autotest_helper_fnc_aviCircleData) select 0) - CBA_missionTime;
            _dead pushBack [call _fnc_count, _left > 590 && { _left <= 1200 }];
            [_flock] call storm_fx_avifauna_fnc_deleteFlock;
            [true, 1, []] call storm_fx_avifauna_fnc_updateMarks;
            _dead pushBack (call _fnc_count);

            // the other dead never were players
            _dead pushBack (count storm_fx_avifauna_record);
            storm_fx_avifauna_set_mark = autotest_aviCircleSettings select 1;
        };
        ["'the unconscious and the dead': not at once, then crows circle over the body for 10 to 20 minutes, once. Nothing over other dead", _dead, [0, [1, true], 0, 0]] call autotest_fnc_checkEqual;

        call autotest_helper_fnc_aviCircleClear;
    }],

    ["The modules and the helper for Zeus", {
        // Eden, over its place, as long as the module exists
        private _module = ["storm_fx_avifauna_Circle", (getPosATL player) vectorAdd [170, 170, 0], [["Count", 7], ["Time", 0]]] call autotest_helper_fnc_aviCircleModule;
        [_module, [], true] call storm_fx_avifauna_fnc_moduleCircle;
        ["the module of Eden lets crows circle", [{ count (_this call autotest_helper_fnc_aviCircleOf) > 0 }, 5, [_module]] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _flock = [_module] call autotest_helper_fnc_aviCircleOf;
        private _target = ([_flock, ["target"]] call autotest_helper_fnc_aviCircleData) select 0;
        ["7 crows over its place, for as long as the module exists", [_flock getOrDefault ["count", 0], [_flock, ["timeEnd", "cause"]] call autotest_helper_fnc_aviCircleData, _target isEqualType [] && { _target distance2D _module < 1 }], [7, [-1, "module"], true]] call autotest_fnc_checkEqual;
        deleteVehicle _module;
        ["deleting the module ends the circle", [{ params ["_flock"]; !("circle" in _flock) }, 8, [_flock]] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["the crows fly away, and no place has to stay empty for them", [[_flock] call autotest_helper_fnc_aviCirclePattern, storm_fx_avifauna_zones], ["leave", []]] call autotest_fnc_checkEqual;
        call autotest_helper_fnc_aviCircleClear;

        // Eden, over a synchronised object, for 5 minutes
        private _object = [[120, 170, 0]] call autotest_helper_fnc_aviCircleObject;
        _module = ["storm_fx_avifauna_Circle", (getPosATL player) vectorAdd [170, 170, 0], [["Count", 0], ["Time", 5]]] call autotest_helper_fnc_aviCircleModule;
        _module synchronizeObjectsAdd [_object];
        private _time = CBA_missionTime;
        [_module, [], true] call storm_fx_avifauna_fnc_moduleCircle;
        ["with a synchronised object", [{ count (_this call autotest_helper_fnc_aviCircleOf) > 0 }, 5, [_module]] call autotest_fnc_waitFor] call autotest_fnc_check;
        _flock = [_module] call autotest_helper_fnc_aviCircleOf;
        private _left = (([_flock, ["timeEnd"]] call autotest_helper_fnc_aviCircleData) select 0) - _time;
        ["the crows circle over the object, for the minutes of the module", [(([_flock, ["target"]] call autotest_helper_fnc_aviCircleData) select 0) isEqualTo _object, _left >= 299 && { _left <= 310 }], [true, true]] call autotest_fnc_checkEqual;
        [_module, [], false] call storm_fx_avifauna_fnc_moduleCircle;
        ["a module that isn't activated does nothing", count storm_fx_avifauna_record, 1] call autotest_fnc_checkEqual;
        call autotest_helper_fnc_aviCircleClear;

        // Zeus, placed on an object: the game leaves the object in a variable of the module
        private _zeus = ["storm_fx_avifauna_Circle_Zeus", (getPosATL player) vectorAdd [120, 170, 0]] call autotest_helper_fnc_aviCircleModule;
        _zeus setVariable ["bis_fnc_curatorAttachObject_object", _object];
        [_zeus, [], true] call storm_fx_avifauna_fnc_moduleCircle;
        ["the module of a Zeus lets crows circle", [{ count (_this call autotest_helper_fnc_aviCircleOf) > 0 }, 5, [_zeus]] call autotest_fnc_waitFor] call autotest_fnc_check;
        _flock = [_zeus] call autotest_helper_fnc_aviCircleOf;
        ["over what it was placed on, until a Zeus deletes it", [_flock, ["target", "timeEnd", "cause"]] call autotest_helper_fnc_aviCircleData, [_object, -1, "module"]] call autotest_fnc_checkEqual;
        isNil {
            [_flock] call autotest_helper_fnc_aviCircleRing;
            [_flock, 4, ([_flock] call autotest_helper_fnc_aviCircleNow) vectorAdd [30, 0, -20], "explosion"] call storm_fx_avifauna_fnc_frighten;
        };
        ["an explosion drives the crows away, and the module of the Zeus goes with them", [{ isNull _this }, 5, _zeus] call autotest_fnc_waitFor] call autotest_fnc_check;
        call autotest_helper_fnc_aviCircleClear;

        // Zeus, placed somewhere else
        _zeus = ["storm_fx_avifauna_Circle_Zeus", (getPosATL player) vectorAdd [170, 120, 0]] call autotest_helper_fnc_aviCircleModule;
        [_zeus, [], true] call storm_fx_avifauna_fnc_moduleCircle;
        ["placed on nothing", [{ count (_this call autotest_helper_fnc_aviCircleOf) > 0 }, 5, [_zeus]] call autotest_fnc_waitFor] call autotest_fnc_check;
        _target = ([[_zeus] call autotest_helper_fnc_aviCircleOf, ["target"]] call autotest_helper_fnc_aviCircleData) select 0;
        ["the crows circle over the place of the module", _target isEqualType [] && { _target distance2D _zeus < 1 }, _target] call autotest_fnc_check;
        call autotest_helper_fnc_aviCircleClear;
        deleteVehicle _zeus;

        // the helper of the server, for crows of a script
        ["condition: no Zeus yet", allCurators, []] call autotest_fnc_checkEqual;
        private _curator = (createGroup [sideLogic, true]) createUnit ["ModuleCurator_F", [0, 0, 0], [], 0, "NONE"];
        autotest_aviCircleObjects pushBack _curator;
        private _place = [[180, 60, 0]] call autotest_helper_fnc_aviCirclePlace;
        isNil { _flock = [_place, 6, -1] call storm_fx_avifauna_fnc_addCircle };
        ["with a Zeus, the crows of a script get a helper", [{ count entities "storm_fx_avifauna_Helper" isEqualTo 1 }, 8] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _helper = (entities "storm_fx_avifauna_Helper") param [0, objNull];
        ["under the middle of the circle, and the Zeus can edit it", [_helper distance2D _place < 2, _helper in curatorEditableObjects _curator], [true, true]] call autotest_fnc_checkEqual;
        deleteVehicle _helper;
        ["a Zeus deletes it: the circle is over", [{ params ["_flock"]; !("circle" in _flock) }, 8, [_flock]] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["the crows fly away, and no place has to stay empty for them", [[_flock] call autotest_helper_fnc_aviCirclePattern, storm_fx_avifauna_zones], ["leave", []]] call autotest_fnc_checkEqual;
        deleteVehicle _curator;

        call autotest_helper_fnc_aviCircleClear;
    }],

    ["Cleanup", {
        call autotest_helper_fnc_aviCircleClear;
        { deleteVehicle _x } forEach autotest_aviCircleObjects;

        storm_fx_avifauna_definition set ["findPlants", autotest_aviCircleFind];
        private _config = [] call storm_fx_avifauna_fnc_getConfig;
        (_config get "causes" get "contagion") set ["chance", autotest_aviCircleChance];
        _config set ["fallen", autotest_aviCircleFallen];
        _config set ["radius", autotest_aviCircleRadius];
        storm_fx_avifauna_set_fallen = autotest_aviCircleSettings select 0;
        storm_fx_avifauna_set_mark = autotest_aviCircleSettings select 1;
        storm_fx_avifauna_set_airMax = autotest_aviCircleSettings select 2;

        ["no flock is left", count storm_fx_avifauna_record, 0] call autotest_fnc_checkEqual;
        private _flocks = missionNamespace getVariable ["storm_fx_avifauna_flocks", objNull];
        ["the other machines know no flock", count ((allVariables _flocks) select { (_x select [0, 6]) == "flock_" && { !isNil { _flocks getVariable _x } } }), 0] call autotest_fnc_checkEqual;
        ["no zone, no place of the fallen and no storm of the test is left", [storm_fx_avifauna_zones, storm_fx_avifauna_fallen, "autotest" in storm_fx_avifauna_storms], [[], [], false]] call autotest_fnc_checkEqual;
        ["no helper object is left", [{ (entities "storm_fx_avifauna_Helper") isEqualTo [] && { count storm_fx_avifauna_helpers isEqualTo 0 } }, 5] call autotest_fnc_waitFor, entities "storm_fx_avifauna_Helper"] call autotest_fnc_check;
        ["no Zeus is left", [{ allCurators isEqualTo [] }, 5] call autotest_fnc_waitFor, allCurators] call autotest_fnc_check;
        ["and the server has forgotten them", [{ storm_fx_avifauna_curators isEqualTo [] }, 5] call autotest_fnc_waitFor, storm_fx_avifauna_curators] call autotest_fnc_check;
        ["no module is left", [{ (entities "Logic") findIf { ((typeOf _x) select [0, 17]) == "storm_fx_avifauna" } < 0 }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["no object and no unit of the test is left", [{ autotest_aviCircleObjects findIf { !isNull _x } < 0 }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["the birds are off", ([] call storm_fx_avifauna_fnc_getValues) get "mode", 0] call autotest_fnc_checkEqual;

        autotest_aviCircleObjects = nil;
        autotest_aviCircleFree = nil;
        autotest_aviCircleFind = nil;
        autotest_aviCircleChance = nil;
        autotest_aviCircleFallen = nil;
        autotest_aviCircleRadius = nil;
        autotest_aviCircleSettings = nil;
        {
            missionNamespace setVariable ["autotest_helper_fnc_aviCircle" + _x, nil];
        } forEach ["Place", "Plant", "Object", "Units", "Module", "At", "Of", "Facts", "Data", "Pattern", "Ring", "Now", "Value", "Clear"];
        ["no variable of the test is left", (allVariables missionNamespace) select { ((_x select [0, 18]) == "autotest_avicircle" || { (_x select [0, 29]) == "autotest_helper_fnc_avicircle" }) && { !isNil { missionNamespace getVariable _x } } }, []] call autotest_fnc_checkEqual;
    }]
]
