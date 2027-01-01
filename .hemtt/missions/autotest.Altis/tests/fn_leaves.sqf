/*
* Author: Zorn
* The effect "leaves": presets, which source wins, how many trees and where, the particle sources on the client,
* the trees of the modules, and the cleanup. Grouping, sending and showing in general are in the suite "placement".
* Invisible helipads stand in for the trees, so their places are known.
* What the leaves look like is nothing a test can tell.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["leaves"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

// a stand-in for a tree, offset from the player
autotest_helper_fnc_leavesTree = {
    params ["_offset"];
    private _tree = createVehicle ["Land_HelipadEmpty_F", (getPosATL player) vectorAdd _offset, [], 0, "CAN_COLLIDE"];
    autotest_leavesObjects pushBack _tree;
    _tree
};

autotest_helper_fnc_leavesUnit = {
    params ["_offset"];
    private _unit = createGroup civilian createUnit ["C_man_1", (getPosATL player) vectorAdd _offset, [], 0, "CAN_COLLIDE"];
    _unit disableAI "all";
    _unit setPosATL ((getPosATL player) vectorAdd _offset);
    autotest_leavesObjects pushBack _unit;
    _unit
};

autotest_helper_fnc_leavesDelete = {
    { deleteVehicle _x } forEach autotest_leavesObjects;
    autotest_leavesObjects = [];
};

// what core_placement knows about the leaves on the server: "active", "sent". Empty without a loop
autotest_helper_fnc_leavesServer = { storm_core_placement_server getOrDefault ["leaves", createHashMap] };
autotest_helper_fnc_leavesSent = { (call autotest_helper_fnc_leavesServer) getOrDefault ["sent", []] };
// and on the client: key -> [state, [particle source, interval without the limit] for each]
autotest_helper_fnc_leavesShown = { (storm_core_placement_client getOrDefault ["leaves", createHashMap]) getOrDefault ["shown", createHashMap] };

autotest_helper_fnc_checkNoLeaves = {
    ["no loop on the server", [{ !("leaves" in storm_core_placement_server) }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
    ["no loop on the client", [{ !("leaves" in storm_core_placement_client) }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
    ["nothing for late joiners", (["leaves"] call autotest_helper_fnc_placementAnswer) select 1, []] call autotest_fnc_checkEqual;
    private _variables = allVariables missionNamespace select {
        (_x select [0, 17]) == "storm_sfx_leaves_" && { !("_fnc_" in toLowerANSI _x) } && { !isNil { missionNamespace getVariable _x } }
    };
    _variables = _variables apply { toLowerANSI _x };
    _variables sort true;
    // the settings always exist
    ["only the settings are left", _variables, ["storm_sfx_leaves_set_background", "storm_sfx_leaves_set_strength"]] call autotest_fnc_checkEqual;
    ["no particle source left", [{ allMissionObjects "#particlesource" isEqualTo [] }, 2] call autotest_fnc_waitFor, allMissionObjects "#particlesource"] call autotest_fnc_check;
};

[
    ["Presets", {
        autotest_leavesObjects = [];

        private _names = "getText (_x >> 'effect') == 'leaves' && { getNumber (_x >> 'scope') == 2 }" configClasses (configFile >> "CfgStorm_EffectPresets");
        _names = _names apply { configName _x };
        _names sort true;
        ["all presets", _names, ["storm_sfx_leaves_Wind"]] call autotest_fnc_checkEqual;

        private _numbers = ["maxtrees", "radiusmin", "radiusmax", "distancemin", "lifemin", "lifemax", "signalmin", "signalmax", "intervalmin", "intervalmax"];
        {
            private _values = [_x] call storm_sfx_leaves_fnc_getValues;
            [_x + ": all numbers are numbers", _numbers select { !((_values getOrDefault [_x, ""]) isEqualType 0) }, []] call autotest_fnc_checkEqual;
            private _cloudlets = ["leaves", "needles", "bush"] apply { _values get _x } select { _x isNotEqualTo "" };
            [_x + ": every cloudlet exists", _cloudlets select { !isClass (configFile >> "CfgCloudlets" >> _x) }, []] call autotest_fnc_checkEqual;
        } forEach _names;

        {
            private _shape = getText (configFile >> "CfgCloudlets" >> _x >> "particleShape");
            private _file = _shape trim ["\", 1];
            if ( (_file select [count _file - 4]) != ".p3d" ) then { _file = _file + ".p3d" };
            [_x + ": the model exists", fileExists _file, _file] call autotest_fnc_check;
        } forEach ["storm_sfx_leaves_Leaf", "storm_sfx_leaves_Leaf_Small", "storm_sfx_leaves_Needle"];

        storm_core_classCache set ["cfgstorm_effectpresets/autotest_other", createHashMapFromArray [["classname", "autotest_other"], ["scope", 2], ["effect", "sound"]]];
        ["a preset of another effect is rejected", count (["autotest_other"] call storm_sfx_leaves_fnc_getValues), 0] call autotest_fnc_checkEqual;

        {
            [_x + " uses the leaves", getText (configFile >> "CfgStorms" >> _x >> "leaves") isNotEqualTo ""] call autotest_fnc_check;
        } forEach ["Sandstorm", "Thunderstorm", "Gale", "Monsoon", "Hurricane"];

        {
            [_x + ": a module class", isClass (configFile >> "CfgVehicles" >> _x)] call autotest_fnc_check;
        } forEach ["storm_sfx_leaves_Tree", "storm_sfx_leaves_Tree_Few", "storm_sfx_leaves_Tree_Many"];
    }],

    ["The wind and the strongest source", {
        ["nothing wants leaves", [] call storm_sfx_leaves_fnc_getSource, []] call autotest_fnc_checkEqual;

        private _values = ["storm_sfx_leaves_Wind"] call storm_sfx_leaves_fnc_getValues;
        ["the preset follows the wind", _values get "signal", "wind"] call autotest_fnc_checkEqual;

        // a storm with half as many trees
        private _storm = +_values;
        _storm set ["maxtrees", 6];
        private _fnc_source = { ([] call storm_sfx_leaves_fnc_getSource) params [["_name", ""], "", ["_intensity", 0]]; [_name, _intensity] };
        storm_sfx_leaves_slots = createHashMapFromArray [["leaves", ["autotest_storm", _storm, 0.5]]];
        [60] call autotest_helper_fnc_windSignal;
        ["the storm alone", call _fnc_source, ["autotest_storm", 0.5]] call autotest_fnc_checkEqual;
        storm_sfx_leaves_set_background = true;
        ["the wind alone wants more trees", call _fnc_source, ["storm_sfx_leaves_Wind", 1]] call autotest_fnc_checkEqual;
        [4] call autotest_helper_fnc_windSignal;
        ["without wind the storm wins", call _fnc_source, ["autotest_storm", 0.5]] call autotest_fnc_checkEqual;
        storm_sfx_leaves_slots = nil;

        // more wind: more trees, in a wider radius
        private _requests = [6, 9, 30] apply {
            [_x] call autotest_helper_fnc_windSignal;
            [[player], 20000, [0, 0, 0]] call storm_sfx_leaves_fnc_getRequest
        };
        private _counts = _requests apply { _x get "count" };
        private _radii = _requests apply { _x get "radius" };
        ["more wind, more trees", (_counts select 0) < (_counts select 1) && { (_counts select 1) < (_counts select 2) }, _counts] call autotest_fnc_check;
        ["more wind, a wider radius", (_radii select 0) < (_radii select 1) && { (_radii select 1) < (_radii select 2) }, _radii] call autotest_fnc_check;
        ["at full strength what the preset says", [_counts select 2, _radii select 2], [_values get "maxtrees", _values get "radiusmax"]] call autotest_fnc_checkEqual;
        ["when the wind gets weaker, trees stay up to the full radius", abs ((_radii select 0) * ((_requests select 0) get "margin") - (_values get "radiusmax")) < 0.01, _requests select 0] call autotest_fnc_check;

        storm_sfx_leaves_set_background = false;
        [] call autotest_helper_fnc_windSignal;
    }],

    ["Picking trees", {
        private _values = +(["storm_sfx_leaves_Wind"] call storm_sfx_leaves_fnc_getValues);
        // half the trees of the preset, and a radius that doesn't change with the intensity
        _values set ["maxtrees", 6];
        _values set ["radiusmin", 80];
        _values set ["radiusmax", 80];
        _values set ["lifemin", 20];
        _values set ["lifemax", 20];

        // what the server does in a tick, with the places, the time, the sight and the wind of the test
        private _fnc_pick = {
            params ["_targets", "_values", "_intensity", "_active", "_find", "_time", ["_visibility", 20000], ["_wind", [0, 0, 0]]];
            storm_sfx_leaves_slots = createHashMapFromArray [["leaves", ["storm_sfx_leaves_Wind", _values, _intensity]]];
            private _request = [_targets, _visibility, _wind] call storm_sfx_leaves_fnc_getRequest;
            storm_sfx_leaves_slots = nil;
            if ( count _request isEqualTo 0 ) exitWith { [] };
            private _definition = +(storm_core_placement_types get "leaves");
            _definition set ["findPlaces", _find];
            [_targets, _request, _active, _definition, _time] call storm_core_placement_fnc_selectPlaces
        };

        // 20 trees around the player, one right next to them
        // global: the finder runs inside of selectPlaces, which has variables of its own
        autotest_leavesStandIns = [];
        for "_i" from 0 to 19 do { autotest_leavesStandIns pushBack ([[(_i - 10) * 6, 30, 0]] call autotest_helper_fnc_leavesTree) };
        private _close = [[2, 0, 0]] call autotest_helper_fnc_leavesTree;
        autotest_leavesStandIns pushBack _close;
        private _find = { autotest_leavesStandIns apply { [_x, "leaves"] } };

        private _picked = [[player], _values, 1, [], _find, 100] call _fnc_pick;
        ["a lone player gets half of maxTrees", count _picked, 3] call autotest_fnc_checkEqual;
        ["never the tree right next to the player", _picked findIf { (_x select 0) isEqualTo _close } < 0] call autotest_fnc_check;
        ["the time comes from the preset", _picked apply { _x select 2 }, [120, 120, 120]] call autotest_fnc_checkEqual;

        private _again = [[player], _values, 1, _picked, _find, 110] call _fnc_pick;
        ["the trees stay while their time runs", _again, _picked] call autotest_fnc_checkEqual;

        private _later = [[player], _values, 1, _picked, _find, 120] call _fnc_pick;
        ["after their time, others take over", count _later isEqualTo 3 && { (_later select 0 select 2) isEqualTo 140 }, _later] call autotest_fnc_check;

        private _half = [[player], _values, 0.5, _picked, _find, 110] call _fnc_pick;
        ["less intensity, fewer trees", count _half, 2] call autotest_fnc_checkEqual;
        ["none at intensity 0", [[player], _values, 0, _picked, _find, 110] call _fnc_pick, []] call autotest_fnc_checkEqual;

        private _group = [player] + ([[3, 0, 0], [-3, 0, 0], [0, 3, 0]] apply { [_x] call autotest_helper_fnc_leavesUnit });
        ["a group of 4 gets all of them", count ([_group, _values, 1, [], _find, 100] call _fnc_pick), 6] call autotest_fnc_checkEqual;

        private _far = [[2000, 0, 0]] call autotest_helper_fnc_leavesUnit;
        private _two = [[player, _far], _values, 1, [], _find, 100] call _fnc_pick;
        ["a player far away gets none of the trees of the others", count _two, 3] call autotest_fnc_checkEqual;
        ["a tree far from everyone is dropped", [[_far], _values, 1, _picked, { [] }, 110] call _fnc_pick, []] call autotest_fnc_checkEqual;

        private _gone = _picked select 0 select 0;
        deleteVehicle _gone;
        [{ isNull _gone }, 2] call autotest_fnc_waitFor;
        ["a deleted tree is dropped", count ([[player], _values, 1, _picked, { [] }, 110] call _fnc_pick), 2] call autotest_fnc_checkEqual;

        // fog: 30 m of sight, and wind from the west
        call autotest_helper_fnc_leavesDelete;
        private _fnc_tree = { [_this] call autotest_helper_fnc_leavesTree };
        private _seen   = [20, 0, 0] call _fnc_tree;
        private _upwind = [-60, 0, 0] call _fnc_tree;
        private _down   = [60, 0, 0] call _fnc_tree;
        private _side   = [0, 60, 0] call _fnc_tree;
        autotest_leavesStandIns = [_seen, _upwind, _down, _side];
        private _fnc_names = { private _list = _this apply { ["seen", "upwind", "down", "side"] select (autotest_leavesStandIns find (_x select 0)) }; _list sort true; _list };
        _values set ["maxtrees", 20];
        ["clear air: all trees within the radius", ([[player], _values, 1, [], _find, 100, 20000, [10, 0, 0]] call _fnc_pick) call _fnc_names, ["down", "seen", "side", "upwind"]] call autotest_fnc_checkEqual;
        private _fog = [[player], _values, 1, [], _find, 100, 30, [10, 0, 0]] call _fnc_pick;
        ["fog: those that can be seen, and those upwind", _fog call _fnc_names, ["seen", "upwind"]] call autotest_fnc_checkEqual;
        ["fog without wind: only those that can be seen", ([[player], _values, 1, [], _find, 100, 30, [0, 0, 0]] call _fnc_pick) call _fnc_names, ["seen"]] call autotest_fnc_checkEqual;
        ["they stay if the fog gets a bit denser", ([[player], _values, 1, _fog, { [] }, 110, 27, [10, 0, 0]] call _fnc_pick) call _fnc_names, ["seen", "upwind"]] call autotest_fnc_checkEqual;

        autotest_leavesStandIns = nil;
        call autotest_helper_fnc_leavesDelete;
    }],

    ["Kinds of plants", {
        // the start has none within 80 m, but enough behind that
        private _plants = [autotest_base, 250] call storm_sfx_leaves_fnc_findTrees;
        ["plants of the terrain are found", count _plants > 0, count _plants] call autotest_fnc_check;
        ["each with a kind that drops something", _plants select { isNull (_x select 0) || { !((_x select 1) in ["leaves", "needles", "bush"]) } }, []] call autotest_fnc_checkEqual;

        private _tree = [[0, 20, 0]] call autotest_helper_fnc_leavesTree;
        ["an unknown model is a tree with leaves", [_tree] call storm_sfx_leaves_fnc_getKind, "leaves"] call autotest_fnc_checkEqual;
        ["or a bush", [_tree, true] call storm_sfx_leaves_fnc_getKind, "bush"] call autotest_fnc_checkEqual;
        private _words = configProperties [configFile >> "CfgStorm_Trees" >> "kindWords", "isArray _x"] apply { configName _x };
        _words sort true;
        ["words for needles and for nothing", _words, ["needles", "none"]] call autotest_fnc_checkEqual;

        ([_tree] call storm_sfx_leaves_fnc_getCrown) params ["_center", "_size"];
        ["the crown is at the plant", _center distance (getPosASL _tree) < 5, _center] call autotest_fnc_check;
        // the leaves start in a box, and none of its corners may be outside of the plant
        {
            _x params ["_plant"];
            (0 boundingBoxReal _plant) params ["_min", "_max"];
            private _narrow = (((_max select 0) - (_min select 0)) min ((_max select 1) - (_min select 1))) / 2;
            ([_plant] call storm_sfx_leaves_fnc_getCrown) params ["", "_crown"];
            private _corner = ((_crown select 0) min (_crown select 1)) * 0.7 * sqrt 2;
            [format ["%1: well inside", (getModelInfo _plant) select 0], _corner < _narrow * 0.4, [_corner, _narrow]] call autotest_fnc_check;
        } forEach (_plants select [0, 5]);
        // a real plant, the stand-in has no size
        private _plant = _plants select 0 select 0;
        ([_plant] call storm_sfx_leaves_fnc_getCrown) params ["_treeCenter", "_treeSize"];
        ([_plant, "bush"] call storm_sfx_leaves_fnc_getCrown) params ["_bushCenter", "_bushSize"];
        ["a bush: flatter, and its top is lower", (_bushSize select 2) < (_treeSize select 2) && { (_bushCenter select 2) + (_bushSize select 2) < (_treeCenter select 2) + (_treeSize select 2) }, [_treeCenter, _treeSize, _bushCenter, _bushSize]] call autotest_fnc_check;
        ["the crown has a size", _size isEqualTypeArray [0, 0, 0], _size] call autotest_fnc_check;

        // the cache of the kinds goes with the loop of the server, which doesn't run here
        storm_sfx_leaves_kinds = nil;
        call autotest_helper_fnc_leavesDelete;
    }],

    ["Particle sources on the client", {
        private _tree = [[0, 25, 0]] call autotest_helper_fnc_leavesTree;
        private _farTree = [[1500, 0, 0]] call autotest_helper_fnc_leavesTree;

        ["leaves", [[_tree, "storm_sfx_leaves_Wind", 0.3, "leaves"], [_farTree, "storm_sfx_leaves_Wind", 0.3, "leaves"]]] call storm_core_placement_fnc_receiveList;
        ["the client loop runs", "leaves" in storm_core_placement_client] call autotest_fnc_check;
        ["only the tree near the camera has a source", count (call autotest_helper_fnc_leavesShown), 1] call autotest_fnc_checkEqual;
        private _sources = (values (call autotest_helper_fnc_leavesShown)) select 0 select 1;
        ["a few leaves: one source", count _sources, 1] call autotest_fnc_checkEqual;
        ["the source is in the crown", (_sources select 0 select 0) distance _tree < 5] call autotest_fnc_check;

        ["leaves", [[_tree, "storm_sfx_leaves_Wind", 1, "leaves"]]] call storm_core_placement_fnc_receiveList;
        private _stormSources = (values (call autotest_helper_fnc_leavesShown)) select 0 select 1;
        ["many leaves: one source too", count _stormSources, 1] call autotest_fnc_checkEqual;
        ["the old source is gone", [{ isNull (_sources select 0 select 0) }, 2] call autotest_fnc_waitFor] call autotest_fnc_check;

        ["leaves", [[_tree, "storm_sfx_leaves_Wind", 1, "none"]]] call storm_core_placement_fnc_receiveList;
        ["a kind without leaves drops nothing", count ((values (call autotest_helper_fnc_leavesShown)) select 0 select 1), 0] call autotest_fnc_checkEqual;

        storm_sfx_leaves_set_strength = 0;
        ["leaves"] call storm_core_placement_fnc_clientTick;
        ["setting at 0 %: no source", count (call autotest_helper_fnc_leavesShown), 0] call autotest_fnc_checkEqual;
        storm_sfx_leaves_set_strength = 1;
        ["leaves"] call storm_core_placement_fnc_clientTick;
        ["back at 100 %", count (call autotest_helper_fnc_leavesShown), 1] call autotest_fnc_checkEqual;

        // many trees in a storm: all of them together drop at most 20 per second
        private _many = [];
        for "_i" from 0 to 29 do { _many pushBack ([[(_i - 15) * 4, 40, 0]] call autotest_helper_fnc_leavesTree) };
        ["leaves", (_many + [_tree]) apply { [_x, "storm_sfx_leaves_Wind", 1, "leaves"] }] call storm_core_placement_fnc_receiveList;
        private _all = [];
        { _all append (_y select 1) } forEach (call autotest_helper_fnc_leavesShown);
        private _wanted = 0;
        { _wanted = _wanted + 1 / (_x select 1) } forEach _all;
        [format ["31 trees in a storm want %1 drops per second", _wanted]] call autotest_fnc_log;
        ["condition: they want more than the limit", _wanted > 20, _wanted] call autotest_fnc_check;

        // count what all sources really drop: the same counting particle as autotest_helper_fnc_countParticles, on each
        {
            _x setParticleParams [
                ["\A3\data_f\cl_basic", 1, 0, 1, 0], "", "Billboard",
                1, 0.1,
                [0, 0, 0], [0, 0, 0], 0, 1, 1, 0,
                [0.01], [[1, 1, 1, 0.01]], [1],
                0, 0,
                "", "helpers\particle.sqf", ""
            ];
            _x setParticleRandom [0, [0, 0, 0], [0, 0, 0], 0, 0, [0, 0, 0, 0], 0, 0];
        } forEach (_all apply { _x select 0 });
        uiSleep 1.5;
        autotest_particles = [];
        private _start = time;
        uiSleep 4;
        private _total = count autotest_particles / (time - _start);
        autotest_particles = nil;
        [format ["all sources together drop %1 per second", _total]] call autotest_fnc_log;
        ["all together at most about 20 per second", _total <= 24, _total] call autotest_fnc_check;
        ["leaves", [[_tree, "storm_sfx_leaves_Wind", 1, "leaves"]]] call storm_core_placement_fnc_receiveList;

        deleteVehicle _tree;
        [{ isNull _tree }, 2] call autotest_fnc_waitFor;
        ["leaves"] call storm_core_placement_fnc_clientTick;
        ["a tree that is gone loses its source", count (call autotest_helper_fnc_leavesShown), 0] call autotest_fnc_checkEqual;
        ["no source is left in the world", [{ _stormSources findIf { !isNull (_x select 0) } < 0 }, 2] call autotest_fnc_waitFor] call autotest_fnc_check;

        ["leaves", []] call storm_core_placement_fnc_receiveList;
        ["an empty list ends the client loop", !("leaves" in storm_core_placement_client)] call autotest_fnc_check;

        call autotest_helper_fnc_leavesDelete;
        call autotest_helper_fnc_checkNoLeaves;
    }],

    ["Trees of the modules", {
        private _tree = [[0, 25, 0]] call autotest_helper_fnc_leavesTree;

        [_tree, "storm_sfx_leaves_Wind", 0.5, -1] call storm_sfx_leaves_fnc_addTree;
        ["the server loop runs", "leaves" in storm_core_placement_server] call autotest_fnc_check;
        ["the tree is sent", call autotest_helper_fnc_leavesSent, [[_tree, "storm_sfx_leaves_Wind", 0.5, "leaves"]]] call autotest_fnc_checkEqual;
        ["late joiners get it", (["leaves"] call autotest_helper_fnc_placementAnswer) select 1 isNotEqualTo []] call autotest_fnc_check;
        ["the client shows it", [{ count (call autotest_helper_fnc_leavesShown) isEqualTo 1 }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;

        [_tree, "storm_sfx_leaves_Wind", 1, -1] call storm_sfx_leaves_fnc_addTree;
        ["a second call replaces the first", count storm_sfx_leaves_fixed, 1] call autotest_fnc_checkEqual;

        [_tree, 0.3] call storm_sfx_leaves_fnc_toggleTree;
        ["Zeus: placing it again takes the leaves away", isNil "storm_sfx_leaves_fixed" || { storm_sfx_leaves_fixed isEqualTo [] }] call autotest_fnc_check;
        call autotest_helper_fnc_checkNoLeaves;

        [_tree, 0.3] call storm_sfx_leaves_fnc_toggleTree;
        ["Zeus: and once more gives them back", count storm_sfx_leaves_fixed, 1] call autotest_fnc_checkEqual;
        ["until the mission ends", storm_sfx_leaves_fixed select 0 select 3, -1] call autotest_fnc_checkEqual;
        [_tree] call storm_sfx_leaves_fnc_removeTree;
        call autotest_helper_fnc_checkNoLeaves;

        // the module of a Zeus stays as a helper
        private _fnc_module = {
            private _module = objNull;
            isNil {
                _module = createGroup sideLogic createUnit ["storm_sfx_leaves_Tree_Few", getPosATL _tree, [], 0, "CAN_COLLIDE"];
                _module setVariable ["BIS_fnc_initModules_disableAutoActivation", true];
            };
            autotest_leavesObjects pushBack _module;
            _module
        };
        private _helper = call _fnc_module;
        [_tree, 0.3, _helper] call storm_sfx_leaves_fnc_toggleTree;
        uiSleep 3;
        ["Zeus: the module stays", !isNull _helper && { count storm_sfx_leaves_fixed isEqualTo 1 }] call autotest_fnc_check;
        deleteVehicle _helper;
        ["Zeus: without it, the leaves stop", [{ isNil "storm_sfx_leaves_fixed" }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        call autotest_helper_fnc_checkNoLeaves;

        _helper = call _fnc_module;
        private _second = call _fnc_module;
        [_tree, 0.3, _helper] call storm_sfx_leaves_fnc_toggleTree;
        [_tree, 0.3, _second] call storm_sfx_leaves_fnc_toggleTree;
        ["Zeus: a second one takes both away", [{ _this findIf { !isNull _x } < 0 }, 3, [_helper, _second]] call autotest_fnc_waitFor] call autotest_fnc_check;
        call autotest_helper_fnc_checkNoLeaves;

        _helper = call _fnc_module;
        [_tree, "storm_sfx_leaves_Wind", 1, 2, _helper] call storm_sfx_leaves_fnc_addTree;
        ["the helper goes when the time is up", [{ isNull _this }, 8, _helper] call autotest_fnc_waitFor] call autotest_fnc_check;
        call autotest_helper_fnc_checkNoLeaves;

        [_tree, "storm_sfx_leaves_Wind", 1, 2] call storm_sfx_leaves_fnc_addTree;
        ["with a duration, the leaves stop by themselves", [{ isNil "storm_sfx_leaves_fixed" }, 8] call autotest_fnc_waitFor] call autotest_fnc_check;
        call autotest_helper_fnc_checkNoLeaves;

        [_tree, "storm_sfx_leaves_Wind", 1, -1] call storm_sfx_leaves_fnc_addTree;
        deleteVehicle _tree;
        ["a tree that is gone loses its leaves", [{ isNil "storm_sfx_leaves_fixed" }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        call autotest_helper_fnc_checkNoLeaves;

        [objNull, "storm_sfx_leaves_Wind"] call storm_sfx_leaves_fnc_addTree;
        ["no tree, nothing happens", isNil "storm_sfx_leaves_fixed"] call autotest_fnc_check;

        call autotest_helper_fnc_leavesDelete;
    }],

    ["Helpers for Zeus", {
        private _fnc_count = { count entities "storm_sfx_leaves_Helper" };
        private _fnc_curator = {
            private _curator = (createGroup [sideLogic, true]) createUnit ["ModuleCurator_F", [0, 0, 0], [], 0, "NONE"];
            autotest_leavesObjects pushBack _curator;
            _curator
        };
        private _fnc_canEdit = { params ["_helper", "_curator"]; _helper in curatorEditableObjects _curator };
        ["condition: no Zeus yet", allCurators, []] call autotest_fnc_checkEqual;

        private _tree = [[0, 25, 0]] call autotest_helper_fnc_leavesTree;
        [_tree, "storm_sfx_leaves_Wind", 1, -1] call storm_sfx_leaves_fnc_addTree;
        uiSleep 0.5;
        ["no Zeus, no helper", call _fnc_count, 0] call autotest_fnc_checkEqual;

        private _first = call _fnc_curator;
        ["with a Zeus, the tree of a script gets one", [{ count entities "storm_sfx_leaves_Helper" isEqualTo 1 }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _helper = (entities "storm_sfx_leaves_Helper") param [0, objNull];
        ["a plain logic, no module", typeOf _helper, "storm_sfx_leaves_Helper"] call autotest_fnc_checkEqual;
        ["at the tree", _helper distance _tree < 2] call autotest_fnc_check;
        ["the Zeus can edit it", [_helper, _first] call _fnc_canEdit] call autotest_fnc_check;
        {
            private _class = configFile >> "CfgVehicles" >> _x;
            private _icon = getText (_class >> "icon");
            [_x + ": the icon exists", "icon_storm" in _icon && { fileExists (_icon trim ["\", 1]) }, _icon] call autotest_fnc_check;
            [_x + ": has a name", getText (_class >> "displayName") isNotEqualTo ""] call autotest_fnc_check;
        } forEach ["storm_sfx_leaves_Helper", "storm_sfx_leaves_Tree_Few", "storm_sfx_leaves_Tree_Many"];

        private _second = call _fnc_curator;
        ["a Zeus that comes later gets it too", [_fnc_canEdit, 5, [_helper, _second]] call autotest_fnc_waitFor] call autotest_fnc_check;

        // the module of a Zeus is the helper itself
        private _moduleTree = [[10, 25, 0]] call autotest_helper_fnc_leavesTree;
        private _module = objNull;
        isNil {
            _module = (createGroup [sideLogic, true]) createUnit ["storm_sfx_leaves_Tree_Few", getPosATL _moduleTree, [], 0, "CAN_COLLIDE"];
            _module setVariable ["BIS_fnc_initModules_disableAutoActivation", true];
        };
        autotest_leavesObjects pushBack _module;
        [_moduleTree, 0.3, _module] call storm_sfx_leaves_fnc_toggleTree;
        ["a module: every Zeus can edit it at once", [_first, _second] select { !([_module, _x] call _fnc_canEdit) }, []] call autotest_fnc_checkEqual;
        ["leaves"] call storm_core_placement_fnc_serverTick;
        ["a module gets no second helper", call _fnc_count, 1] call autotest_fnc_checkEqual;
        private _third = call _fnc_curator;
        ["a module: also a Zeus that comes later", [_fnc_canEdit, 5, [_module, _third]] call autotest_fnc_waitFor] call autotest_fnc_check;

        // both faster than the 2 seconds of the loop
        ["leaves"] call storm_core_placement_fnc_serverTick;
        deleteVehicle _module;
        ["a deleted module stops the leaves at once", [{ count (call autotest_helper_fnc_leavesSent) isEqualTo 1 }, 1] call autotest_fnc_waitFor] call autotest_fnc_check;
        deleteVehicle _helper;
        ["a deleted helper too", [{ isNil "storm_sfx_leaves_fixed" && { (call autotest_helper_fnc_leavesSent) isEqualTo [] } }, 1] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["also on the client", [{ !("leaves" in storm_core_placement_client) }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;

        // a storm, with the plants of the terrain
        private _position = getPosATL player;
        private _plants = [autotest_base, 250] call storm_sfx_leaves_fnc_findTrees;
        // nothing may hurt the player: a place near a plant on land, without objects and not steep. Without one they stay here
        private _canBeHurt = isDamageAllowed player;
        player allowDamage false;
        {
            private _plant = _x select 0;
            private _spot = [getPosATL _plant, 3, 50, 3, 0, 0.3, 0, [], [_position, _position]] call BIS_fnc_findSafePos;
            if ( _spot distance2D _plant <= 50 && { !surfaceIsWater _spot } ) exitWith { player setPosATL [_spot select 0, _spot select 1, 0] };
        } forEach _plants;
        ["leaves", "storm_sfx_leaves_Wind", 1] call storm_sfx_leaves_fnc_apply;
        private _active = +((call autotest_helper_fnc_leavesServer) getOrDefault ["active", []]);
        ["condition: the storm has trees", count _active > 0, count _active] call autotest_fnc_check;
        ["every tree of the storm has a helper", count (missionNamespace getVariable ["storm_sfx_leaves_helpers", createHashMap]), count _active] call autotest_fnc_checkEqual;

        autotest_leavesKey = str getPosWorld (_active select 0 select 0);
        deleteVehicle (storm_sfx_leaves_helpers get autotest_leavesKey);
        private _fnc_isOut = { (call autotest_helper_fnc_leavesSent) findIf { (str getPosWorld (_x select 0)) isEqualTo autotest_leavesKey } < 0 };
        ["its helper deleted: the tree is out of the list", [_fnc_isOut, 1] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _staysOut = true;
        for "_i" from 1 to 30 do {
            // all trees are chosen anew
            (call autotest_helper_fnc_leavesServer) set ["active", []];
            ["leaves"] call storm_core_placement_fnc_serverTick;
            if !( call _fnc_isOut ) then { _staysOut = false };
        };
        ["and stays out while the storm lasts", _staysOut] call autotest_fnc_check;
        uiSleep 0.5;
        ["no helper without a tree", { !(_x in values storm_sfx_leaves_helpers) } count entities "storm_sfx_leaves_Helper", 0] call autotest_fnc_checkEqual;
        ["the trees that the server ended aren't blocked", keys storm_sfx_leaves_blocked, [autotest_leavesKey]] call autotest_fnc_checkEqual;

        ["leaves"] call storm_sfx_leaves_fnc_remove;
        ["after the storm it is free again", isNil "storm_sfx_leaves_blocked"] call autotest_fnc_check;
        ["no helper is left", [{ entities "storm_sfx_leaves_Helper" isEqualTo [] }, 5] call autotest_fnc_waitFor,
            (entities "storm_sfx_leaves_Helper") apply { [_x, typeOf _x, getPosATL _x, alive _x, simulationEnabled _x, local _x] }] call autotest_fnc_check;

        player setPosATL _position;
        player allowDamage _canBeHurt;
        autotest_leavesKey = nil;
        call autotest_helper_fnc_leavesDelete;
        call autotest_helper_fnc_checkNoLeaves;
    }],

    ["Through a storm", {
        // which plants of the terrain it picks is random. This checks the chain and the cleanup
        storm_core_classCache set ["cfgstorms/autotest_leaves", createHashMapFromArray [
            ["classname", "autotest_leaves"], ["scope", 2], ["displayname", ""],
            ["leaves", "storm_sfx_leaves_Wind"]
        ]];
        ["autotest_leaves", 2, 1] call storm_core_fnc_request;
        ["the slot arrives", [{ count (missionNamespace getVariable ["storm_sfx_leaves_slots", createHashMap]) > 0 }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["the server loop runs", "leaves" in storm_core_placement_server] call autotest_fnc_check;

        [0] call storm_core_fnc_stop;
        [10] call autotest_helper_fnc_checkClean;
        call autotest_helper_fnc_checkNoLeaves;
    }]
]
