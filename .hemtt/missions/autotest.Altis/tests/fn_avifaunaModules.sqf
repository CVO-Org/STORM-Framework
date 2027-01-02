/*
* Author: Zorn
* The modules of fx_avifauna and the script functions behind them: a flock in one tree, on an object or at a place, a flock that
* is used to noise, scaring a flock, removing flocks, zones without birds, the module of the mission, the helper objects for
* Zeus, and the cleanup.
* The functions of the modules are called by hand: a module that a script creates doesn't run by itself here. Invisible helipads
* stand in for the plants, and the test says which plants a flock finds. A flight is ended by hand instead of waiting for it.
* What Eden and Zeus show of the modules is nothing a test can tell.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["avifaunaModules"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

// a stand-in for a plant of a height, offset from the player: [plant, [where the birds sit ASL, height]]
autotest_helper_fnc_aviModulesPlant = {
    params ["_offset", "_height"];
    private _plant = createVehicle ["Land_HelipadEmpty_F", (getPosATL player) vectorAdd _offset, [], 0, "CAN_COLLIDE"];
    autotest_aviModulesObjects pushBack _plant;
    [_plant, [(getPosASL _plant) vectorAdd [0, 0, _height * 0.8], _height]]
};

// a module like Eden or a Zeus creates it, with its attributes as variables. It doesn't run by itself: the test calls its function
autotest_helper_fnc_aviModulesModule = {
    params ["_class", "_position", ["_attributes", []]];
    private _module = objNull;
    // in one frame: the module framework goes on in the next one
    isNil {
        _module = (createGroup [sideLogic, true]) createUnit [_class, _position, [], 0, "CAN_COLLIDE"];
        _module setVariable ["BIS_fnc_initModules_disableAutoActivation", true];
        _module setPosATL _position;
        { _module setVariable _x } forEach _attributes;
    };
    autotest_aviModulesObjects pushBack _module;
    _module
};

// the flocks that live in a plant, on an object or at a place
autotest_helper_fnc_aviModulesAt = {
    params ["_home"];
    private _flocks = [];
    isNil { _flocks = [_home] call storm_fx_avifauna_fnc_getFlocks };
    _flocks
};

// the flock that goes with a module or another helper object, or an empty hashmap
autotest_helper_fnc_aviModulesOf = {
    params ["_helper"];
    ((values storm_fx_avifauna_record) select { _helper in (_x get "helpers") }) param [0, createHashMap]
};

// values of a flock, "?" for one it doesn't have: so a flock that is missing fails a check and not the script
autotest_helper_fnc_aviModulesFacts = {
    params ["_flock", "_keys"];
    _keys apply { _flock getOrDefault [_x, "?"] }
};

// the pattern of the flight of a flock, "" if it sits
autotest_helper_fnc_aviModulesFlight = {
    params ["_flock"];
    (_flock getOrDefault ["flight", []]) param [0, ""]
};

// the flock sits at home again and nothing is afraid. Call it within isNil
autotest_helper_fnc_aviModulesReset = {
    params ["_flock"];
    if ( count _flock isEqualTo 0 ) exitWith {};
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
    if ( _flock get "isPublic" ) then { [_flock] call storm_fx_avifauna_fnc_publish };
};

// what the other machines know of a flock, empty if they don't know it
autotest_helper_fnc_aviModulesValue = {
    params ["_flock"];
    (missionNamespace getVariable ["storm_fx_avifauna_flocks", objNull]) getVariable [format ["flock_%1", _flock getOrDefault ["id", -1]], []]
};

// whether a place is in a zone without birds
autotest_helper_fnc_aviModulesBlocked = {
    params ["_position"];
    private _isBlocked = false;
    isNil { _isBlocked = [_position] call storm_fx_avifauna_fnc_isBlocked };
    _isBlocked
};

// all flocks go at once, and no zone is left
autotest_helper_fnc_aviModulesClear = {
    isNil {
        { [_x] call storm_fx_avifauna_fnc_deleteFlock } forEach (values storm_fx_avifauna_record);
        storm_fx_avifauna_zones = [];
        storm_fx_avifauna_cells = createHashMap;
        storm_fx_avifauna_retreats = createHashMap;
    };
};

[
    ["Config of the modules", {
        autotest_aviModulesObjects = [];

        // the plants a flock finds are those the test names, for each kind
        autotest_aviModulesFind = storm_fx_avifauna_definition get "findPlants";
        autotest_aviModulesFree = createHashMapFromArray [["group", []], ["pair", []]];
        storm_fx_avifauna_definition set ["findPlants", {
            params ["", "", "", "_request"];
            +(autotest_aviModulesFree getOrDefault [_request get "kind", []])
        }];

        // no flock takes its neighbour with it, except where a test wants it to, and no new flock flies in from far away
        private _config = [] call storm_fx_avifauna_fnc_getConfig;
        private _contagion = _config get "causes" get "contagion";
        autotest_aviModulesChance = _contagion get "chance";
        _contagion set ["chance", 0];
        autotest_aviModulesArrive = _config get "arriveshare";
        _config set ["arriveshare", 0];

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
            ["storm_fx_avifauna_Mission", false],
            ["storm_fx_avifauna_Tree", false],
            ["storm_fx_avifauna_Tree_Group", true],
            ["storm_fx_avifauna_Tree_Pair", true],
            ["storm_fx_avifauna_Tree_Group_Tame", true],
            ["storm_fx_avifauna_Tree_Pair_Tame", true],
            ["storm_fx_avifauna_Scare", false],
            ["storm_fx_avifauna_Scare_Zeus", true],
            ["storm_fx_avifauna_Remove", false],
            ["storm_fx_avifauna_Remove_Away", true],
            ["storm_fx_avifauna_Remove_Instant", true],
            ["storm_fx_avifauna_Remove_All_Away", true],
            ["storm_fx_avifauna_Remove_All_Instant", true]
        ];

        private _helper = configFile >> "CfgVehicles" >> "storm_fx_avifauna_Helper";
        private _icon = getText (_helper >> "icon");
        ["the helper: a logic that only a script creates", [getNumber (_helper >> "scope"), getNumber (_helper >> "scopeCurator"), getText (_helper >> "function")], [1, 0, ""]] call autotest_fnc_checkEqual;
        ["the helper: the icon exists", fileExists (_icon trim ["\", 1]), _icon] call autotest_fnc_check;
        ["the helper: has a name", getText (_helper >> "displayName") isNotEqualTo ""] call autotest_fnc_check;
    }],

    ["A flock that a script sets", {
        private _group = ([] call storm_fx_avifauna_fnc_getConfig) get "kinds" get "group";
        // birds of a group in a plant of a height, as storm_fx_avifauna_fnc_addFlock works it out
        private _fnc_count = {
            params ["_height"];
            round linearConversion [_group get "heightmin", (_group get "heightmax") max ((_group get "heightmin") + 1), _height, _group get "countmin", _group get "countmax", true]
        };
        ["condition: no flock yet", count storm_fx_avifauna_record, 0] call autotest_fnc_checkEqual;

        // onto an object
        private _tower = createVehicle ["Land_Cargo_Tower_V1_F", (getPosATL player) vectorAdd [150, 120, 0], [], 0, "CAN_COLLIDE"];
        autotest_aviModulesObjects pushBack _tower;
        [_tower, "group"] call storm_fx_avifauna_fnc_addTree;
        private _flocks = [_tower] call autotest_helper_fnc_aviModulesAt;
        ["a script puts a flock onto an object", count _flocks, 1] call autotest_fnc_checkEqual;
        private _flock = _flocks param [0, createHashMap];
        ["a group that stays, and isn't used to noise", [_flock, ["kind", "isFixed", "isTame", "level", "home"]] call autotest_helper_fnc_aviModulesFacts, ["group", true, false, 0, _tower]] call autotest_fnc_checkEqual;
        private _perch = [_tower, _group get "perch"] call storm_fx_avifauna_fnc_getPerch;
        ["the birds sit in its upper part", [_flock, ["homePosition"]] call autotest_helper_fnc_aviModulesFacts, [_perch select 0]] call autotest_fnc_checkEqual;
        ["how many they are follows its height", [_flock, ["count"]] call autotest_helper_fnc_aviModulesFacts, [[_perch select 1] call _fnc_count]] call autotest_fnc_checkEqual;
        ["the others are told while the birds are off", [{ _this getOrDefault ["isPublic", false] }, 10, _flock] call autotest_fnc_waitFor] call autotest_fnc_check;

        // again, for the same object
        [_tower, "pair", true] call storm_fx_avifauna_fnc_addTree;
        _flocks = [_tower] call autotest_helper_fnc_aviModulesAt;
        ["a second call replaces the first", [count _flocks, count storm_fx_avifauna_record], [1, 1]] call autotest_fnc_checkEqual;
        ["now a pair that is used to noise", [_flocks param [0, createHashMap], ["kind", "isTame", "count"]] call autotest_helper_fnc_aviModulesFacts, ["pair", true, 2]] call autotest_fnc_checkEqual;
        ["the others don't know the first flock any more", _flock call autotest_helper_fnc_aviModulesValue, []] call autotest_fnc_checkEqual;

        [_tower] call storm_fx_avifauna_fnc_removeTree;
        ["taken away again, nothing is left", count storm_fx_avifauna_record, 0] call autotest_fnc_checkEqual;

        // at a place, 17.5 m above the ground
        private _spot = (getPosATL player) vectorAdd [-150, 120, 0];
        private _place = [_spot select 0, _spot select 1, (getTerrainHeightASL _spot) + 17.5];
        [_place, "group"] call storm_fx_avifauna_fnc_addTree;
        _flock = ([_place] call autotest_helper_fnc_aviModulesAt) param [0, createHashMap];
        ["a script puts a flock at a place", [_flock, ["home", "homePosition", "isFixed"]] call autotest_helper_fnc_aviModulesFacts, [_place, _place, true]] call autotest_fnc_checkEqual;
        ["a place is as tall as it is above the ground", [_flock, ["count"]] call autotest_helper_fnc_aviModulesFacts, [8]] call autotest_fnc_checkEqual;

        // nothing to put it into
        [objNull, "group"] call storm_fx_avifauna_fnc_addTree;
        [_place, "owl"] call storm_fx_avifauna_fnc_addTree;
        ["no object or a kind that doesn't exist: nothing happens, and the flock that is there stays", [count storm_fx_avifauna_record, count ([_place] call autotest_helper_fnc_aviModulesAt)], [1, 1]] call autotest_fnc_checkEqual;

        // taken away, flying
        ["condition: the others know the flock at the place", [{ _this getOrDefault ["isPublic", false] }, 10, _flock] call autotest_fnc_waitFor] call autotest_fnc_check;
        [_place, false] call storm_fx_avifauna_fnc_removeTree;
        ["taken away without haste, it leaves the area", [[_flock] call autotest_helper_fnc_aviModulesFlight, [_flock, ["isRemoved"]] call autotest_helper_fnc_aviModulesFacts], ["leave", [true]]] call autotest_fnc_checkEqual;
        isNil { if ( count _flock > 0 ) then { [_flock] call storm_fx_avifauna_fnc_land } };
        ["and is forgotten when it is gone", [{ count storm_fx_avifauna_record isEqualTo 0 }, 10] call autotest_fnc_waitFor, count storm_fx_avifauna_record] call autotest_fnc_check;
    }],

    ["Flocks of the modules", {
        private _group = ([] call storm_fx_avifauna_fnc_getConfig) get "kinds" get "group";
        private _fnc_count = {
            params ["_height"];
            round linearConversion [_group get "heightmin", (_group get "heightmax") max ((_group get "heightmin") + 1), _height, _group get "countmin", _group get "countmax", true]
        };

        // Zeus, on a tree of the terrain
        private _tree = ((nearestTerrainObjects [autotest_base, ["TREE"], 1500, true, true]) select { damage _x < 1 }) param [0, objNull];
        ["condition: the terrain has a tree", !isNull _tree] call autotest_fnc_check;
        private _module = ["storm_fx_avifauna_Tree_Group", getPosATL _tree] call autotest_helper_fnc_aviModulesModule;
        [_module, [], true] call storm_fx_avifauna_fnc_moduleTree;
        private _flock = ([_tree] call autotest_helper_fnc_aviModulesAt) param [0, createHashMap];
        ["Zeus: the module puts a group into the tree it is placed on", [_flock, ["kind", "isFixed", "isTame", "home"]] call autotest_helper_fnc_aviModulesFacts, ["group", true, false, _tree]] call autotest_fnc_checkEqual;
        private _perch = [_tree, _group get "perch"] call storm_fx_avifauna_fnc_getPerch;
        ["how many they are follows the height of the tree", [_flock, ["count"]] call autotest_helper_fnc_aviModulesFacts, [[_perch select 1] call _fnc_count]] call autotest_fnc_checkEqual;
        ["the module stays at the tree, as the helper of the flock", [_flock, ["helpers"]] call autotest_helper_fnc_aviModulesFacts, [[_module]]] call autotest_fnc_checkEqual;

        private _second = ["storm_fx_avifauna_Tree_Group_Tame", getPosATL _tree] call autotest_helper_fnc_aviModulesModule;
        [_second, [], true] call storm_fx_avifauna_fnc_moduleTree;
        ["Zeus: a second module on the same tree takes the flock away", [_tree] call autotest_helper_fnc_aviModulesAt, []] call autotest_fnc_checkEqual;
        ["and both modules with it", [{ _this findIf { !isNull _x } < 0 }, 3, [_module, _second]] call autotest_fnc_waitFor] call autotest_fnc_check;

        // Zeus, where no tree is
        private _spot = (getPosATL player) vectorAdd [60, -60, 0];
        ["condition: no tree within 15 m of the place", nearestTerrainObjects [_spot, ["TREE"], 15, false, true], []] call autotest_fnc_checkEqual;
        _module = ["storm_fx_avifauna_Tree_Group_Tame", _spot] call autotest_helper_fnc_aviModulesModule;
        [_module, [], true] call storm_fx_avifauna_fnc_moduleTree;
        _flock = [_module] call autotest_helper_fnc_aviModulesOf;
        ["Zeus: without a tree, a group that is used to noise", [_flock, ["kind", "isFixed", "isTame"]] call autotest_helper_fnc_aviModulesFacts, ["group", true, true]] call autotest_fnc_checkEqual;
        private _home = _flock getOrDefault ["home", [0, 0, 0]];
        ["it sits where the module is", _home isEqualType [] && { _home distance (getPosASL _module) < 0.5 }, _home] call autotest_fnc_check;

        private _id = _flock getOrDefault ["id", -1];
        private _position = _flock getOrDefault ["homePosition", [0, 0, 0]];
        deleteVehicle _module;
        ["Zeus: the module deleted, the flock goes", [{ !(_this in storm_fx_avifauna_record) }, 5, _id] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["and the server keeps the place empty for a while", [_position] call autotest_helper_fnc_aviModulesBlocked] call autotest_fnc_check;
        isNil { storm_fx_avifauna_zones = [] };

        // Eden, with a synchronised object
        private _object = ([[120, -120, 0], 5] call autotest_helper_fnc_aviModulesPlant) select 0;
        _module = ["storm_fx_avifauna_Tree", (getPosATL _object) vectorAdd [5, 0, 0], [["Kind", "pair"], ["Tame", true]]] call autotest_helper_fnc_aviModulesModule;
        _module synchronizeObjectsAdd [_object];
        if ( _object in (synchronizedObjects _module) ) then {
            [_module, [], true] call storm_fx_avifauna_fnc_moduleTree;
            ["Eden: the module puts its flock onto the synchronised object", [{ ([_this] call autotest_helper_fnc_aviModulesAt) isNotEqualTo [] }, 5, _object] call autotest_fnc_waitFor] call autotest_fnc_check;
            _flock = ([_object] call autotest_helper_fnc_aviModulesAt) param [0, createHashMap];
            ["Eden: kind and 'used to noise' come from its attributes", [_flock, ["kind", "isTame", "helpers"]] call autotest_helper_fnc_aviModulesFacts, ["pair", true, [_module]]] call autotest_fnc_checkEqual;
        } else {
            ["a script can't synchronise an object with a module here, so that isn't tested", true] call autotest_fnc_check;
        };

        // Eden, with nothing near
        _spot = (getPosATL player) vectorAdd [-60, -60, 0];
        _module = ["storm_fx_avifauna_Tree", _spot, [["Kind", "group"], ["Tame", false]]] call autotest_helper_fnc_aviModulesModule;
        [_module, [], false] call storm_fx_avifauna_fnc_moduleTree;
        uiSleep 1;
        ["Eden: a module that isn't activated does nothing", count ([_module] call autotest_helper_fnc_aviModulesOf), 0] call autotest_fnc_checkEqual;
        [_module, [], true] call storm_fx_avifauna_fnc_moduleTree;
        ["Eden: activated, its flock comes", [{ count ([_this] call autotest_helper_fnc_aviModulesOf) > 0 }, 5, _module] call autotest_fnc_waitFor] call autotest_fnc_check;
        _flock = [_module] call autotest_helper_fnc_aviModulesOf;
        ["Eden: without an object and a tree, a group where the module is", [_flock, ["kind", "isFixed", "isTame"]] call autotest_helper_fnc_aviModulesFacts, ["group", true, false]] call autotest_fnc_checkEqual;
        _home = _flock getOrDefault ["home", [0, 0, 0]];
        ["at its place", _home isEqualType [] && { _home distance (getPosASL _module) < 0.5 }, _home] call autotest_fnc_check;

        private _before = _flock getOrDefault ["id", -1];
        [_module, [], true] call storm_fx_avifauna_fnc_moduleTree;
        ["Eden: started again by a trigger, its flock is set anew", [{
            params ["_module", "_before"];
            (([_module] call autotest_helper_fnc_aviModulesOf) getOrDefault ["id", _before]) isNotEqualTo _before
        }, 5, [_module, _before]] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["Eden: and it is still the only one there", count ([getPosASL _module] call autotest_helper_fnc_aviModulesAt), 1] call autotest_fnc_checkEqual;

        call autotest_helper_fnc_aviModulesClear;
        ["Eden: the module stays when the server takes its flock away", !isNull _module] call autotest_fnc_check;
    }],

    ["Used to noise", {
        private _tame = objNull;
        private _wild = objNull;
        isNil {
            _tame = ([[200, 0, 0], 17.5] call autotest_helper_fnc_aviModulesPlant) select 0;
            _wild = ([[-400, 0, 0], 17.5] call autotest_helper_fnc_aviModulesPlant) select 0;
            [_tame, "group", true] call storm_fx_avifauna_fnc_addTree;
            [_wild, "group"] call storm_fx_avifauna_fnc_addTree;
        };
        _tame = ([_tame] call autotest_helper_fnc_aviModulesAt) param [0, createHashMap];
        _wild = ([_wild] call autotest_helper_fnc_aviModulesAt) param [0, createHashMap];
        ["condition: the others know both flocks", [{ _this findIf { !(_x getOrDefault ["isPublic", false]) } < 0 }, 10, [_tame, _wild]] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _perch = _tame getOrDefault ["homePosition", [0, 0, 0]];

        // a shot far away
        private _lifted = [];
        isNil {
            { [_x] call autotest_helper_fnc_aviModulesReset } forEach [_tame, _wild];
            [(_wild get "homePosition") vectorAdd [150, 0, 0], "shot"] call storm_fx_avifauna_fnc_disturb;
            [_perch vectorAdd [150, 0, 0], "shot"] call storm_fx_avifauna_fnc_disturb;
            _lifted = [([_wild] call autotest_helper_fnc_aviModulesFlight) isNotEqualTo "", [_tame] call autotest_helper_fnc_aviModulesFlight, (_tame get "fright") select 0];
        };
        ["a shot far away lifts a flock, but not one that is used to noise", _lifted, [true, "", 0]] call autotest_fnc_checkEqual;

        // vehicles and aircraft
        private _levels = [];
        isNil {
            { [_x] call autotest_helper_fnc_aviModulesReset } forEach [_tame, _wild];
            _levels = [
                ([_wild, 2, (_wild get "homePosition") vectorAdd [30, 0, 0], "vehicle"] call storm_fx_avifauna_fnc_frighten) > 0,
                [_tame, 2, _perch vectorAdd [30, 0, 0], "vehicle"] call storm_fx_avifauna_fnc_frighten,
                [_tame, 2, _perch vectorAdd [30, 0, 100], "aircraft"] call storm_fx_avifauna_fnc_frighten
            ];
        };
        ["neither does a vehicle or an aircraft", _levels, [true, 0, 0]] call autotest_fnc_checkEqual;

        // what still frightens it
        private _bullet = false;
        private _after = "";
        private _explosion = false;
        private _shot = false;
        isNil {
            [_tame] call autotest_helper_fnc_aviModulesReset;
            [_perch vectorAdd [0, -250, 0], "shot", [0, 1, 0]] call storm_fx_avifauna_fnc_disturb;
            _bullet = ([_tame] call autotest_helper_fnc_aviModulesFlight) isNotEqualTo "";

            [_tame] call autotest_helper_fnc_aviModulesReset;
            [_perch vectorAdd [150, 0, 0], "shot"] call storm_fx_avifauna_fnc_disturb;
            _after = [_tame] call autotest_helper_fnc_aviModulesFlight;

            [_tame] call autotest_helper_fnc_aviModulesReset;
            [_perch vectorAdd [300, 0, 0], "explosion"] call storm_fx_avifauna_fnc_disturb;
            _explosion = ([_tame] call autotest_helper_fnc_aviModulesFlight) isNotEqualTo "";

            [_tame] call autotest_helper_fnc_aviModulesReset;
            [_perch vectorAdd [50, 0, 0], "shot"] call storm_fx_avifauna_fnc_disturb;
            _shot = ([_tame] call autotest_helper_fnc_aviModulesFlight) isNotEqualTo "";

            { [_x] call autotest_helper_fnc_aviModulesReset } forEach [_tame, _wild];
        };
        ["a bullet that passes close still frightens it", _bullet] call autotest_fnc_check;
        ["that alarm doesn't end what it is used to: the next far shot leaves it cold", _after, ""] call autotest_fnc_checkEqual;
        ["an explosion frightens it", _explosion] call autotest_fnc_check;
        ["and so does a shot nearby", _shot] call autotest_fnc_check;

        call autotest_helper_fnc_aviModulesClear;
    }],

    ["Scaring a flock", {
        private _first = objNull;
        private _second = objNull;
        isNil {
            _first = ([[200, 0, 0], 17.5] call autotest_helper_fnc_aviModulesPlant) select 0;
            _second = ([[200, 60, 0], 17.5] call autotest_helper_fnc_aviModulesPlant) select 0;
            [_first, "group"] call storm_fx_avifauna_fnc_addTree;
            [_second, "group"] call storm_fx_avifauna_fnc_addTree;
        };
        private _near = [[400, 0, 0], 17.5] call autotest_helper_fnc_aviModulesPlant;
        autotest_aviModulesFree set ["group", [_near]];

        private _flock = ([_first] call autotest_helper_fnc_aviModulesAt) param [0, createHashMap];
        private _neighbour = ([_second] call autotest_helper_fnc_aviModulesAt) param [0, createHashMap];
        ["condition: the others know both flocks", [{ _this findIf { !(_x getOrDefault ["isPublic", false]) } < 0 }, 10, [_flock, _neighbour]] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _perch = _flock getOrDefault ["homePosition", [0, 0, 0]];
        private _level2 = ([] call storm_fx_avifauna_fnc_getConfig) get "kinds" get "group" get "level2";

        // by script
        private _done = [_perch vectorAdd [150, 0, 0]] call storm_fx_avifauna_fnc_scare;
        ["no flock within 100 m: nothing happens", [_done, [_flock] call autotest_helper_fnc_aviModulesFlight], [false, ""]] call autotest_fnc_checkEqual;
        _done = [_perch vectorAdd [150, 0, 0], 200] call storm_fx_avifauna_fnc_scare;
        ["with a bigger radius the nearest flock takes off", [_done, [_flock] call autotest_helper_fnc_aviModulesFlight, [_neighbour] call autotest_helper_fnc_aviModulesFlight], [true, "nearby", ""]] call autotest_fnc_checkEqual;
        ["to a plant nearby", [_flock, ["level", "place", "position"]] call autotest_helper_fnc_aviModulesFacts, [2, _near select 0, (_near select 1) select 0]] call autotest_fnc_checkEqual;
        ["afraid enough to stay away for a while", ((_flock getOrDefault ["fright", [0, 0]]) select 0) >= _level2, _flock getOrDefault ["fright", []]] call autotest_fnc_check;
        ["the others see it fly", ((_flock call autotest_helper_fnc_aviModulesValue) param [6, []]) param [0, ""], "nearby"] call autotest_fnc_checkEqual;

        isNil { if ( count _flock > 0 ) then { [_flock] call storm_fx_avifauna_fnc_land } };
        sleep 5;
        ["it doesn't fly home at once", [[_flock, ["level"]] call autotest_helper_fnc_aviModulesFacts, [_flock] call autotest_helper_fnc_aviModulesFlight], [[2], ""]] call autotest_fnc_checkEqual;

        // the flock next to it
        private _contagion = ([] call storm_fx_avifauna_fnc_getConfig) get "causes" get "contagion";
        _contagion set ["chance", 1];
        isNil { { [_x] call autotest_helper_fnc_aviModulesReset } forEach [_flock, _neighbour] };
        _done = [_first] call storm_fx_avifauna_fnc_scare;
        ["an object says where, too", [_done, [_flock] call autotest_helper_fnc_aviModulesFlight], [true, "nearby"]] call autotest_fnc_checkEqual;
        ["the flock next to it may follow", [{ ([_this] call autotest_helper_fnc_aviModulesFlight) isNotEqualTo "" }, 8, _neighbour] call autotest_fnc_waitFor] call autotest_fnc_check;
        _contagion set ["chance", 0];
        isNil { { [_x] call autotest_helper_fnc_aviModulesReset } forEach [_flock, _neighbour] };

        // Eden
        private _module = ["storm_fx_avifauna_Scare", getPosATL _first] call autotest_helper_fnc_aviModulesModule;
        [_module, [], false] call storm_fx_avifauna_fnc_moduleScare;
        uiSleep 1;
        ["Eden: a module that isn't activated does nothing", [_flock] call autotest_helper_fnc_aviModulesFlight, ""] call autotest_fnc_checkEqual;
        [_module, [], true] call storm_fx_avifauna_fnc_moduleScare;
        ["Eden: activated, it scares the flock next to it", [{ ([_this] call autotest_helper_fnc_aviModulesFlight) isEqualTo "nearby" }, 5, _flock] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["Eden: the module stays, so a trigger can start it again", !isNull _module] call autotest_fnc_check;
        isNil { { [_x] call autotest_helper_fnc_aviModulesReset } forEach [_flock, _neighbour] };

        // Zeus
        _module = ["storm_fx_avifauna_Scare_Zeus", getPosATL _first] call autotest_helper_fnc_aviModulesModule;
        [_module, [], true] call storm_fx_avifauna_fnc_moduleScare;
        ["Zeus: the module scares the flock next to it", [{ ([_this] call autotest_helper_fnc_aviModulesFlight) isEqualTo "nearby" }, 5, _flock] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["Zeus: and is gone then", [{ isNull _this }, 3, _module] call autotest_fnc_waitFor] call autotest_fnc_check;
        isNil { { [_x] call autotest_helper_fnc_aviModulesReset } forEach [_flock, _neighbour] };

        // Zeus, and no flock is there
        autotest_aviModulesFeedback = "";
        private _handler = ["storm_fx_avifauna_feedback", { autotest_aviModulesFeedback = _this select 0 }] call CBA_fnc_addEventHandler;
        _module = ["storm_fx_avifauna_Scare_Zeus", (getPosATL player) vectorAdd [0, -1500, 0]] call autotest_helper_fnc_aviModulesModule;
        [_module, [], true] call storm_fx_avifauna_fnc_moduleScare;
        ["Zeus: without a flock near, the Zeus is told", [{ autotest_aviModulesFeedback isEqualTo "STR_storm_fx_avifauna_module_noFlock" }, 3] call autotest_fnc_waitFor, autotest_aviModulesFeedback] call autotest_fnc_check;
        ["in words", (localize "STR_storm_fx_avifauna_module_noFlock") isNotEqualTo ""] call autotest_fnc_check;
        ["and no flock took off", [[_flock] call autotest_helper_fnc_aviModulesFlight, [_neighbour] call autotest_helper_fnc_aviModulesFlight], ["", ""]] call autotest_fnc_checkEqual;
        ["storm_fx_avifauna_feedback", _handler] call CBA_fnc_removeEventHandler;
        autotest_aviModulesFeedback = nil;

        autotest_aviModulesFree set ["group", []];
        call autotest_helper_fnc_aviModulesClear;
    }],

    ["Removing flocks", {
        ["condition: no flock left from the test before", count storm_fx_avifauna_record, 0] call autotest_fnc_checkEqual;

        private _plants = [[200, 0, 0], [260, 0, 0], [900, 0, 0]] apply { ([_x, 17.5] call autotest_helper_fnc_aviModulesPlant) select 0 };
        isNil { { [_x, "group"] call storm_fx_avifauna_fnc_addTree } forEach _plants };
        private _flocks = _plants apply { ([_x] call autotest_helper_fnc_aviModulesAt) param [0, createHashMap] };
        ["condition: the others know the three flocks", [{ _this findIf { !(_x getOrDefault ["isPublic", false]) } < 0 }, 10, _flocks] call autotest_fnc_waitFor] call autotest_fnc_check;

        // at once
        private _count = [getPosASL (_plants select 0), 30, true] call storm_fx_avifauna_fnc_removeFlocks;
        ["at once: the flock within the radius is gone, also for the others", [_count, count storm_fx_avifauna_record, (_flocks select 0) call autotest_helper_fnc_aviModulesValue], [1, 2, []]] call autotest_fnc_checkEqual;

        // flying away
        private _second = _flocks select 1;
        _count = [_plants select 1, 30] call storm_fx_avifauna_fnc_removeFlocks;
        ["flying away: the flock leaves the area", [_count, [_second] call autotest_helper_fnc_aviModulesFlight, [_second, ["isRemoved", "level"]] call autotest_helper_fnc_aviModulesFacts], [1, "leave", [true, 4]]] call autotest_fnc_checkEqual;
        ["the others see it fly", ((_second call autotest_helper_fnc_aviModulesValue) param [6, []]) param [0, ""], "leave"] call autotest_fnc_checkEqual;
        ["a second call doesn't count it again", [_plants select 1, 30] call storm_fx_avifauna_fnc_removeFlocks, 0] call autotest_fnc_checkEqual;
        sleep 5;
        ["the server doesn't bring it home", [_second] call autotest_helper_fnc_aviModulesFlight, "leave"] call autotest_fnc_checkEqual;
        isNil { if ( count _second > 0 ) then { [_second] call storm_fx_avifauna_fnc_land } };
        ["when it is gone, nothing is left of it", [{ !(_this in storm_fx_avifauna_record) }, 10, _second getOrDefault ["id", -1]] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["the flock far away is still there", [count storm_fx_avifauna_record, (_flocks select 2) getOrDefault ["id", -1] in storm_fx_avifauna_record], [1, true]] call autotest_fnc_checkEqual;

        // a flock that nobody sees
        private _unseen = [];
        isNil {
            [_plants select 0, "group"] call storm_fx_avifauna_fnc_addTree;
            _unseen = [[_plants select 0, 30] call storm_fx_avifauna_fnc_removeFlocks, count storm_fx_avifauna_record];
        };
        ["a flock that nobody would see fly is gone at once", _unseen, [1, 1]] call autotest_fnc_checkEqual;

        // the whole map
        [_plants select 0, "pair"] call storm_fx_avifauna_fnc_addTree;
        _count = [[0, 0, 0], 0, true] call storm_fx_avifauna_fnc_removeFlocks;
        ["the whole map: all flocks go", [_count, count storm_fx_avifauna_record], [2, 0]] call autotest_fnc_checkEqual;
        ["and new ones may come at once: no zone", storm_fx_avifauna_zones, []] call autotest_fnc_checkEqual;

        // Eden: flying away, new flocks may come at once
        [_plants select 0, "group"] call storm_fx_avifauna_fnc_addTree;
        private _flock = ([_plants select 0] call autotest_helper_fnc_aviModulesAt) param [0, createHashMap];
        ["condition: the others know the new flock", [{ _this getOrDefault ["isPublic", false] }, 10, _flock] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _module = ["storm_fx_avifauna_Remove", getPosATL (_plants select 0), [["Radius", 50], ["Manner", 0], ["Afterwards", 0], ["Time", 600]]] call autotest_helper_fnc_aviModulesModule;
        [_module, [], false] call storm_fx_avifauna_fnc_moduleRemove;
        ["Eden: a module that isn't activated does nothing", [_flock] call autotest_helper_fnc_aviModulesFlight, ""] call autotest_fnc_checkEqual;
        [_module, [], true] call storm_fx_avifauna_fnc_moduleRemove;
        ["Eden: the flocks around the module fly away", [[_flock] call autotest_helper_fnc_aviModulesFlight, storm_fx_avifauna_zones], ["leave", []]] call autotest_fnc_checkEqual;
        isNil { if ( count _flock > 0 ) then { [_flock] call storm_fx_avifauna_fnc_land } };
        ["Eden: and are forgotten when they are gone", [{ count storm_fx_avifauna_record isEqualTo 0 }, 10] call autotest_fnc_waitFor, count storm_fx_avifauna_record] call autotest_fnc_check;

        // Eden: at once, and no new flock for a time
        [_plants select 0, "group"] call storm_fx_avifauna_fnc_addTree;
        _module = ["storm_fx_avifauna_Remove", getPosATL (_plants select 0), [["Radius", 50], ["Manner", 1], ["Afterwards", 1], ["Time", 3]]] call autotest_helper_fnc_aviModulesModule;
        [_module, [], true] call storm_fx_avifauna_fnc_moduleRemove;
        private _center = getPosASL (_plants select 0);
        ["Eden: at once, and no new flock for a time", [count storm_fx_avifauna_record, count storm_fx_avifauna_zones, [_center] call autotest_helper_fnc_aviModulesBlocked], [0, 1, true]] call autotest_fnc_checkEqual;
        ["Eden: after that time they may come again", [{ !([_this] call autotest_helper_fnc_aviModulesBlocked) }, 6, _center] call autotest_fnc_waitFor] call autotest_fnc_check;

        call autotest_helper_fnc_aviModulesClear;
    }],

    ["Zones without birds", {
        private _center = getPosASL player;
        private _in = _center vectorAdd [100, 0, 0];
        private _out = _center vectorAdd [400, 0, 0];

        // for a time
        [_center, 300, true, 3] call storm_fx_avifauna_fnc_removeFlocks;
        ["for a time no flock comes within the radius", [[_in] call autotest_helper_fnc_aviModulesBlocked, [_out] call autotest_helper_fnc_aviModulesBlocked], [true, false]] call autotest_fnc_checkEqual;
        ["after it they may again", [{ !([_this] call autotest_helper_fnc_aviModulesBlocked) }, 6, _in] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["and the zone is gone", storm_fx_avifauna_zones, []] call autotest_fnc_checkEqual;

        // the whole map, until the mission ends
        [_center, 0, true, -1] call storm_fx_avifauna_fnc_removeFlocks;
        ["the whole map, without an end", [[_out] call autotest_helper_fnc_aviModulesBlocked, (storm_fx_avifauna_zones param [0, []]) select [1, 3]], [true, [0, -1, []]]] call autotest_fnc_checkEqual;
        isNil { storm_fx_avifauna_zones = [] };

        // while an object exists
        private _object = ([[0, 40, 0], 1] call autotest_helper_fnc_aviModulesPlant) select 0;
        [_center, 200, true, -1, _object] call storm_fx_avifauna_fnc_removeFlocks;
        [_center, 300, true, -1, _object] call storm_fx_avifauna_fnc_removeFlocks;
        ["with an object: called again, it has one zone, the new one", storm_fx_avifauna_zones apply { _x select [1, 3] }, [[300, -1, [_object]]]] call autotest_fnc_checkEqual;
        ["which counts", [[_in] call autotest_helper_fnc_aviModulesBlocked, [_out] call autotest_helper_fnc_aviModulesBlocked], [true, false]] call autotest_fnc_checkEqual;
        deleteVehicle _object;
        ["until the object is deleted", [{ !([_this] call autotest_helper_fnc_aviModulesBlocked) }, 5, _in] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["then the zone is gone", storm_fx_avifauna_zones, []] call autotest_fnc_checkEqual;

        // Zeus: the module is the zone
        private _module = ["storm_fx_avifauna_Remove_Instant", getPosATL player] call autotest_helper_fnc_aviModulesModule;
        [_module, [], true] call storm_fx_avifauna_fnc_moduleRemove;
        ["Zeus: the module keeps 300 m around it free", [[_in] call autotest_helper_fnc_aviModulesBlocked, [_out] call autotest_helper_fnc_aviModulesBlocked], [true, false]] call autotest_fnc_checkEqual;
        ["Zeus: it stays, and the zone ends with it", [!isNull _module, storm_fx_avifauna_zones apply { _x select [1, 3] }], [true, [[300, -1, [_module]]]]] call autotest_fnc_checkEqual;
        deleteVehicle _module;
        ["Zeus: the module deleted, flocks may come again", [{ !([_this] call autotest_helper_fnc_aviModulesBlocked) }, 5, _in] call autotest_fnc_waitFor] call autotest_fnc_check;
        _module = ["storm_fx_avifauna_Remove_All_Away", getPosATL player] call autotest_helper_fnc_aviModulesModule;
        [_module, [], true] call storm_fx_avifauna_fnc_moduleRemove;
        ["Zeus: the module for the whole map", [_out] call autotest_helper_fnc_aviModulesBlocked] call autotest_fnc_check;
        deleteVehicle _module;
        ["Zeus: deleted, the map is free again", [{ !([_this] call autotest_helper_fnc_aviModulesBlocked) }, 5, _out] call autotest_fnc_waitFor] call autotest_fnc_check;

        // where the server looks for a place for a new flock
        private _inside = [[100, 0, 0], 17.5] call autotest_helper_fnc_aviModulesPlant;
        private _outside = [[400, 0, 0], 17.5] call autotest_helper_fnc_aviModulesPlant;
        autotest_aviModulesFree set ["group", [_inside, _outside]];
        private _request = createHashMapFromArray [["kind", "group"]];
        private _places = [];
        private _remembered = [];
        private _notRemembered = [];
        private _id = -1;
        isNil {
            storm_fx_avifauna_zones = [[_center, 300, -1, []]];
            _places = ([getPosATL player, 600, 5, _request] call storm_fx_avifauna_fnc_findPlaces) apply { _x select 0 };

            // a flock that is only remembered: the server didn't set it for good, and no player is near it
            storm_fx_avifauna_zones = [];
            private _flock = ["group", _inside select 0, _inside select 1] call storm_fx_avifauna_fnc_addFlock;
            _id = _flock get "id";
            _remembered = [getPosATL player, 600, 5, _request] call storm_fx_avifauna_fnc_findPlaces;
            storm_fx_avifauna_zones = [[_center, 300, -1, []]];
            _notRemembered = ([getPosATL player, 600, 5, _request] call storm_fx_avifauna_fnc_findPlaces) apply { _x select 0 };
            [_flock] call storm_fx_avifauna_fnc_deleteFlock;
            storm_fx_avifauna_zones = [];
        };
        ["a plant in a zone is no place for a new flock", _places, [_outside select 0]] call autotest_fnc_checkEqual;
        ["a flock that is only remembered is offered again", _remembered, [[_inside select 0, _id]]] call autotest_fnc_checkEqual;
        ["but not in a zone", _notRemembered, [_outside select 0]] call autotest_fnc_checkEqual;

        // a flock that flees
        private _far = ([[450, 0, 0], 17.5] call autotest_helper_fnc_aviModulesPlant) select 0;
        [_far, "group"] call storm_fx_avifauna_fnc_addTree;
        private _flock = ([_far] call autotest_helper_fnc_aviModulesAt) param [0, createHashMap];
        autotest_aviModulesFree set ["group", [_inside]];
        private _flights = [];
        isNil {
            storm_fx_avifauna_zones = [[_center, 300, -1, []]];
            [_flock] call autotest_helper_fnc_aviModulesReset;
            _flights pushBack (([_flock, 2, nil, false] call storm_fx_avifauna_fnc_takeOff) param [0, ""]);
            storm_fx_avifauna_zones = [];
            [_flock] call autotest_helper_fnc_aviModulesReset;
            _flights pushBack (([_flock, 2, nil, false] call storm_fx_avifauna_fnc_takeOff) param [0, ""]);
            [_flock] call autotest_helper_fnc_aviModulesReset;
        };
        ["a flock that flees doesn't land in a zone: without another plant it leaves the area", _flights, ["leave", "nearby"]] call autotest_fnc_checkEqual;
        call autotest_helper_fnc_aviModulesClear;

        // with the birds on: the module of Eden, while it exists
        _module = ["storm_fx_avifauna_Remove", getPosATL player, [["Radius", 500], ["Manner", 1], ["Afterwards", 2], ["Time", 600]]] call autotest_helper_fnc_aviModulesModule;
        [_module, [], true] call storm_fx_avifauna_fnc_moduleRemove;
        ["Eden: the module keeps its place free while it exists", storm_fx_avifauna_zones apply { _x select [1, 3] }, [[500, -1, [_module]]]] call autotest_fnc_checkEqual;

        private _groups = [[120, 0, 0], [0, 150, 0], [-130, -60, 0]] apply { [_x, 17.5] call autotest_helper_fnc_aviModulesPlant };
        private _pairs = [[60, 60, 0], [-70, 50, 0], [0, -90, 0]] apply { [_x, 5] call autotest_helper_fnc_aviModulesPlant };
        autotest_aviModulesFree set ["group", _groups];
        autotest_aviModulesFree set ["pair", _pairs];
        // 6 flocks for a group of 4 or more: Altis has 0.6 of them, and a lone player gets one group and two pairs
        storm_fx_avifauna_amount = 1 / 0.6;
        storm_fx_avifauna_mode = 1;
        sleep 8;
        ["with the birds on, no flock comes into the zone", count storm_fx_avifauna_record, 0] call autotest_fnc_checkEqual;

        private _tree = (_groups select 0) select 0;
        [_tree, "pair"] call storm_fx_avifauna_fnc_addTree;
        _flock = ([_tree] call autotest_helper_fnc_aviModulesAt) param [0, createHashMap];
        ["a flock that a script sets is still allowed there", [{ _this getOrDefault ["isPublic", false] }, 10, _flock] call autotest_fnc_waitFor] call autotest_fnc_check;
        sleep 4;
        ["and stays the only one", count storm_fx_avifauna_record, 1] call autotest_fnc_checkEqual;

        deleteVehicle _module;
        ["without the module, the flocks of the player come", [{ count storm_fx_avifauna_record isEqualTo 4 }, 40] call autotest_fnc_waitFor, count storm_fx_avifauna_record] call autotest_fnc_check;
        ["none of them into the plant of the script", count ([_tree] call autotest_helper_fnc_aviModulesAt), 1] call autotest_fnc_checkEqual;

        storm_fx_avifauna_amount = nil;
        storm_fx_avifauna_mode = nil;
        ["turned off, only the flock of the script is left", [{ count storm_fx_avifauna_record isEqualTo 1 }, 20] call autotest_fnc_waitFor, count storm_fx_avifauna_record] call autotest_fnc_check;

        autotest_aviModulesFree set ["group", []];
        autotest_aviModulesFree set ["pair", []];
        call autotest_helper_fnc_aviModulesClear;
    }],

    ["The module of the mission", {
        ["condition: no script variable and no module yet", [isNil "storm_fx_avifauna_mode", isNil "storm_fx_avifauna_amount", isNil "storm_fx_avifauna_sensitivity", isNil "storm_fx_avifauna_module"], [true, true, true, true]] call autotest_fnc_checkEqual;

        private _values = [];
        private _limits = [];
        private _defaults = [];
        private _script = -1;
        private _notActivated = false;
        private _fnc_values = {
            private _all = [] call storm_fx_avifauna_fnc_getValues;
            [_all get "mode", _all get "amount", _all get "sensitivity"]
        };
        // in one frame, so the server doesn't place a flock with these values
        isNil {
            private _module = (createGroup [sideLogic, true]) createUnit ["storm_fx_avifauna_Mission", [0, 0, 0], [], 0, "NONE"];
            _module setVariable ["BIS_fnc_initModules_disableAutoActivation", true];
            autotest_aviModulesObjects pushBack _module;

            { _module setVariable _x } forEach [["Mode", 2], ["Amount", 150], ["Sensitivity", 50]];
            [_module, [], false] call storm_fx_avifauna_fnc_moduleMission;
            _notActivated = isNil "storm_fx_avifauna_module";
            [_module, [], true] call storm_fx_avifauna_fnc_moduleMission;
            _values = call _fnc_values;

            storm_fx_avifauna_sensitivity = 2;
            _script = (call _fnc_values) select 2;
            storm_fx_avifauna_sensitivity = nil;

            storm_fx_avifauna_module = nil;
            { _module setVariable _x } forEach [["Mode", 0], ["Amount", 500], ["Sensitivity", -20]];
            [_module, [], true] call storm_fx_avifauna_fnc_moduleMission;
            _limits = call _fnc_values;

            storm_fx_avifauna_module = nil;
            { _module setVariable [_x, nil] } forEach ["Mode", "Amount", "Sensitivity"];
            [_module, [], true] call storm_fx_avifauna_fnc_moduleMission;
            _defaults = call _fnc_values;

            storm_fx_avifauna_module = nil;
        };
        ["a module that isn't activated sets nothing", _notActivated] call autotest_fnc_check;
        ["the module says whether there are birds, how many, and how easily frightened: percent become shares", _values, [2, 1.5, 0.5]] call autotest_fnc_checkEqual;
        ["a script variable counts before the module", _script, 2] call autotest_fnc_checkEqual;
        ["off, and the percent stay between 0 and 200", _limits, [0, 2, 0]] call autotest_fnc_checkEqual;
        ["without attributes: as the terrain says, 100 percent", _defaults, [1, 1, 1]] call autotest_fnc_checkEqual;
        ["after the test the settings count again", isNil "storm_fx_avifauna_module"] call autotest_fnc_check;
    }],

    ["Helpers for Zeus", {
        private _fnc_count = { count entities "storm_fx_avifauna_Helper" };
        private _fnc_curator = {
            private _curator = (createGroup [sideLogic, true]) createUnit ["ModuleCurator_F", [0, 0, 0], [], 0, "NONE"];
            autotest_aviModulesObjects pushBack _curator;
            _curator
        };
        private _fnc_canEdit = { params ["_helper", "_curator"]; _helper in curatorEditableObjects _curator };
        ["condition: no Zeus yet", allCurators, []] call autotest_fnc_checkEqual;

        private _plant = ([[200, 0, 0], 17.5] call autotest_helper_fnc_aviModulesPlant) select 0;
        [_plant, "group"] call storm_fx_avifauna_fnc_addTree;
        private _flock = ([_plant] call autotest_helper_fnc_aviModulesAt) param [0, createHashMap];
        uiSleep 3;
        ["no Zeus, no helper", call _fnc_count, 0] call autotest_fnc_checkEqual;

        private _first = call _fnc_curator;
        ["with a Zeus, the flock of a script gets one", [{ count entities "storm_fx_avifauna_Helper" isEqualTo 1 }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _helper = (entities "storm_fx_avifauna_Helper") param [0, objNull];
        ["a plain logic, no module", typeOf _helper, "storm_fx_avifauna_Helper"] call autotest_fnc_checkEqual;
        ["at the plant", _helper distance _plant < 2] call autotest_fnc_check;
        ["the Zeus can edit it", [_helper, _first] call _fnc_canEdit] call autotest_fnc_check;

        private _second = call _fnc_curator;
        ["a Zeus that comes later gets it too", [_fnc_canEdit, 5, [_helper, _second]] call autotest_fnc_waitFor] call autotest_fnc_check;

        // the module of a Zeus is the helper itself
        private _module = ["storm_fx_avifauna_Tree_Group", (getPosATL player) vectorAdd [60, -60, 0]] call autotest_helper_fnc_aviModulesModule;
        [_module, [], true] call storm_fx_avifauna_fnc_moduleTree;
        private _moduleFlock = [_module] call autotest_helper_fnc_aviModulesOf;
        ["condition: the module has its flock", count _moduleFlock > 0] call autotest_fnc_check;
        ["a module: every Zeus can edit it at once", [_first, _second] select { !([_module, _x] call _fnc_canEdit) }, []] call autotest_fnc_checkEqual;
        isNil { [] call storm_fx_avifauna_fnc_serverTick };
        ["a module gets no second helper", call _fnc_count, 1] call autotest_fnc_checkEqual;

        // the module that keeps a place free, far away from the flocks
        private _zone = ["storm_fx_avifauna_Remove_Instant", (getPosATL player) vectorAdd [0, -2000, 0]] call autotest_helper_fnc_aviModulesModule;
        [_zone, [], true] call storm_fx_avifauna_fnc_moduleRemove;
        ["a module that keeps a place free: every Zeus can edit it at once", [_first, _second] select { !([_zone, _x] call _fnc_canEdit) }, []] call autotest_fnc_checkEqual;

        private _third = call _fnc_curator;
        ["a Zeus that comes later gets the helper and both modules", [{
            params ["_objects", "_curator"];
            _objects findIf { !(_x in curatorEditableObjects _curator) } < 0
        }, 5, [[_helper, _module, _zone], _third]] call autotest_fnc_waitFor] call autotest_fnc_check;

        // a Zeus deletes the helper
        private _id = _flock getOrDefault ["id", -1];
        private _perch = _flock getOrDefault ["homePosition", [0, 0, 0]];
        deleteVehicle _helper;
        ["a deleted helper takes its flock away", [{ !(_this in storm_fx_avifauna_record) }, 5, _id] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["and the server keeps that plant empty", [_perch] call autotest_helper_fnc_aviModulesBlocked] call autotest_fnc_check;
        ["for ten minutes", (storm_fx_avifauna_zones select { (_x select 0) isEqualTo _perch }) apply { round (((_x select 2) - CBA_missionTime) / 60) }, [10]] call autotest_fnc_checkEqual;
        ["no helper is left of it", [{ count entities "storm_fx_avifauna_Helper" isEqualTo 0 }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;

        // a Zeus deletes the module
        private _moduleId = _moduleFlock getOrDefault ["id", -1];
        deleteVehicle _module;
        ["a deleted module takes its flock away too", [{ !(_this in storm_fx_avifauna_record) }, 5, _moduleId] call autotest_fnc_waitFor] call autotest_fnc_check;

        // a flock that the server places around the players
        private _wild = [[-200, 0, 0], 17.5] call autotest_helper_fnc_aviModulesPlant;
        private _other = [[-260, 0, 0], 17.5] call autotest_helper_fnc_aviModulesPlant;
        private _facts = [];
        isNil {
            private _placed = ["group", _wild select 0, _wild select 1] call storm_fx_avifauna_fnc_addFlock;
            private _placedId = _placed get "id";
            [] call storm_fx_avifauna_fnc_updateHelpers;
            _facts pushBack (_placedId in storm_fx_avifauna_helpers);
            _placed set ["isNear", true];
            [] call storm_fx_avifauna_fnc_updateHelpers;
            private _own = storm_fx_avifauna_helpers getOrDefault [_placedId, objNull];
            _facts pushBack [typeOf _own, _own distance2D (_wild select 0) < 1, [_own, _first] call _fnc_canEdit];
            // it has moved to another plant
            _placed set ["home", _other select 0];
            _placed set ["homePosition", (_other select 1) select 0];
            [] call storm_fx_avifauna_fnc_updateHelpers;
            _facts pushBack [(storm_fx_avifauna_helpers getOrDefault [_placedId, objNull]) isEqualTo _own, _own distance2D (_other select 0) < 1];
            _placed set ["isNear", false];
            [] call storm_fx_avifauna_fnc_updateHelpers;
            _facts pushBack (_placedId in storm_fx_avifauna_helpers);
            [_placed] call storm_fx_avifauna_fnc_deleteFlock;
        };
        ["a flock of the server that no player is near has no helper", _facts param [0, "?"], false] call autotest_fnc_checkEqual;
        ["a player is near it: it has one at its home, and the Zeus can edit it", _facts param [1, []], ["storm_fx_avifauna_Helper", true, true]] call autotest_fnc_checkEqual;
        ["the flock has another home: the same helper is there now", _facts param [2, []], [true, true]] call autotest_fnc_checkEqual;
        ["nobody is near it any more: the helper goes", _facts param [3, "?"], false] call autotest_fnc_checkEqual;
        ["and no helper is left", [{ count entities "storm_fx_avifauna_Helper" isEqualTo 0 }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;

        // a script sets a flock again, and takes it away itself
        private _zones = count storm_fx_avifauna_zones;
        [_plant, "pair"] call storm_fx_avifauna_fnc_addTree;
        ["a script can still set a flock into that plant, and it has its helper at once", [count ([_plant] call autotest_helper_fnc_aviModulesAt), call _fnc_count], [1, 1]] call autotest_fnc_checkEqual;
        [_plant] call storm_fx_avifauna_fnc_removeTree;
        ["taken away by the script, its helper goes", [{ count entities "storm_fx_avifauna_Helper" isEqualTo 0 }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["and the plant isn't kept empty for that", count storm_fx_avifauna_zones, _zones] call autotest_fnc_checkEqual;

        // no Zeus any more
        [_plant, "group"] call storm_fx_avifauna_fnc_addTree;
        ["condition: a flock with a helper again", call _fnc_count, 1] call autotest_fnc_checkEqual;
        { deleteVehicle _x } forEach [_first, _second, _third];
        ["when the last Zeus is gone, the helper goes", [{ count entities "storm_fx_avifauna_Helper" isEqualTo 0 }, 8] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["the flock stays", count ([_plant] call autotest_helper_fnc_aviModulesAt), 1] call autotest_fnc_checkEqual;

        deleteVehicle _zone;
        call autotest_helper_fnc_aviModulesClear;
    }],

    ["Cleanup", {
        call autotest_helper_fnc_aviModulesClear;
        { deleteVehicle _x } forEach autotest_aviModulesObjects;

        storm_fx_avifauna_definition set ["findPlants", autotest_aviModulesFind];
        private _config = [] call storm_fx_avifauna_fnc_getConfig;
        (_config get "causes" get "contagion") set ["chance", autotest_aviModulesChance];
        _config set ["arriveshare", autotest_aviModulesArrive];

        ["no flock is left", count storm_fx_avifauna_record, 0] call autotest_fnc_checkEqual;
        private _flocks = missionNamespace getVariable ["storm_fx_avifauna_flocks", objNull];
        ["the other machines know no flock", count ((allVariables _flocks) select { (_x select [0, 6]) == "flock_" && { !isNil { _flocks getVariable _x } } }), 0] call autotest_fnc_checkEqual;
        ["no zone is left", storm_fx_avifauna_zones, []] call autotest_fnc_checkEqual;
        ["no helper object is left", [{ (entities "storm_fx_avifauna_Helper") isEqualTo [] && { count storm_fx_avifauna_helpers isEqualTo 0 } }, 5] call autotest_fnc_waitFor, entities "storm_fx_avifauna_Helper"] call autotest_fnc_check;
        ["no Zeus is left", [{ allCurators isEqualTo [] }, 5] call autotest_fnc_waitFor, allCurators] call autotest_fnc_check;
        ["and the server has forgotten them", [{ storm_fx_avifauna_curators isEqualTo [] }, 5] call autotest_fnc_waitFor, storm_fx_avifauna_curators] call autotest_fnc_check;
        ["no module is left", [{ (entities "Logic") findIf { ((typeOf _x) select [0, 17]) == "storm_fx_avifauna" } < 0 }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["no object of the test is left", autotest_aviModulesObjects findIf { !isNull _x }, -1] call autotest_fnc_checkEqual;
        ["the birds are as the settings say", [isNil "storm_fx_avifauna_mode", isNil "storm_fx_avifauna_amount", isNil "storm_fx_avifauna_sensitivity", isNil "storm_fx_avifauna_module"], [true, true, true, true]] call autotest_fnc_checkEqual;
        ["and off", ([] call storm_fx_avifauna_fnc_getValues) get "mode", 0] call autotest_fnc_checkEqual;

        autotest_aviModulesObjects = nil;
        autotest_aviModulesFree = nil;
        autotest_aviModulesFind = nil;
        autotest_aviModulesChance = nil;
        autotest_aviModulesArrive = nil;
        autotest_aviModulesFeedback = nil;
        ["no variable of the test is left", (allVariables missionNamespace) select { (_x select [0, 19]) == "autotest_avimodules" && { !isNil { missionNamespace getVariable _x } } }, []] call autotest_fnc_checkEqual;
    }]
]
