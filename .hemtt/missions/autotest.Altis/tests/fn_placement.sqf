/*
* Author: Zorn
* The addon core_placement: how players are grouped, how places are picked and dropped, when the list is sent, and what a client
* shows. With a type of its own, whose places and effects are stand-ins. Real late joiners are tested in the mission mptest.VR.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["placement"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

#define TYPE "autotest_places"

// a place, offset from the player
autotest_helper_fnc_placementPlace = { (getPosASL player) vectorAdd _this };

autotest_helper_fnc_placementUnit = {
    private _unit = createGroup civilian createUnit ["C_man_1", (getPosATL player) vectorAdd _this, [], 0, "CAN_COLLIDE"];
    _unit disableAI "all";
    _unit setPosATL ((getPosATL player) vectorAdd _this);
    autotest_placementObjects pushBack _unit;
    _unit
};

autotest_helper_fnc_placementDelete = {
    { deleteVehicle _x } forEach autotest_placementObjects;
    autotest_placementObjects = [];
};

// registers the type with stand-ins. They write down what is called, and read what they return from autotest_placement...
autotest_helper_fnc_placementRegister = {
    params [ ["_more", []] ];
    autotest_placementNeeded = true;
    autotest_placementList = [];
    autotest_placementCalls = [];
    autotest_placementKeep = false;
    private _definition = createHashMapFromArray [
        ["isNeeded",       { autotest_placementNeeded }],
        ["getRequest",     { autotest_placementSuspend = canSuspend; createHashMap }],
        ["findPlaces",     { [] }],
        ["getList",        { autotest_placementList }],
        ["onStop",         { autotest_placementCalls pushBack "stop" }],
        ["serverInterval", 2],
        ["show",           { params ["_entry"]; autotest_placementCalls pushBack ["show", _entry select 1]; _entry select 1 }],
        ["hide",           { params ["_data"]; autotest_placementCalls pushBack ["hide", _data] }],
        ["afterTick",      { autotest_placementKeep }],
        ["clientInterval", 1],
        ["viewDistance",   200]
    ];
    _definition merge [createHashMapFromArray _more, true];
    [TYPE, _definition] call storm_core_placement_fnc_register;
};

autotest_helper_fnc_placementUnregister = {
    ["no loop on the server", TYPE in storm_core_placement_server, false] call autotest_fnc_checkEqual;
    ["no loop on the client", TYPE in storm_core_placement_client, false] call autotest_fnc_checkEqual;
    storm_core_placement_types deleteAt TYPE;
    { missionNamespace setVariable [_x, nil] } forEach [
        "autotest_placementNeeded", "autotest_placementList", "autotest_placementCalls", "autotest_placementKeep", "autotest_placementSuspend"
    ];
};

[
    ["Grouping", {
        autotest_placementObjects = [];

        ["nobody, no group", [[], 100] call storm_core_placement_fnc_groupTargets, []] call autotest_fnc_checkEqual;
        ["a lone player is a group", [[player], 100] call storm_core_placement_fnc_groupTargets, [[player, [player]]]] call autotest_fnc_checkEqual;

        private _near = [[10, 0, 0], [20, 0, 0], [10, 10, 0]] apply { _x call autotest_helper_fnc_placementUnit };
        private _far = [[1000, 0, 0], [1010, 0, 0]] apply { _x call autotest_helper_fnc_placementUnit };
        ["three players, one group", ([_near, 100] call storm_core_placement_fnc_groupTargets) apply { count (_x select 1) }, [3]] call autotest_fnc_checkEqual;

        private _groups = [_near + _far, 100] call storm_core_placement_fnc_groupTargets;
        private _sizes = _groups apply { count (_x select 1) };
        _sizes sort true;
        ["players far away are a group of their own", _sizes, [2, 3]] call autotest_fnc_checkEqual;
        ["the leader is a member", _groups findIf { !((_x select 0) in (_x select 1)) }, -1] call autotest_fnc_checkEqual;

        // a row in which everyone is near the next one, but not near all of them
        private _row = [0, 60, 120, 180, 240, 300] apply { [_x, 50, 0] call autotest_helper_fnc_placementUnit };
        _groups = [_row, 100] call storm_core_placement_fnc_groupTargets;
        private _members = [];
        { _members append (_x select 1) } forEach _groups;
        ["a row: everyone is in exactly one group", count _members isEqualTo 6 && { _row findIf { !(_x in _members) } < 0 }, _groups] call autotest_fnc_check;
        private _isSame = true;
        for "_i" from 1 to 10 do {
            if ( ([_row call BIS_fnc_arrayShuffle, 100] call storm_core_placement_fnc_groupTargets) isNotEqualTo _groups ) then { _isSame = false };
        };
        ["the same groups for any order of the units", _isSame] call autotest_fnc_check;

        private _targets = [] call storm_core_placement_fnc_getTargets;
        ["the player is a target", player in _targets] call autotest_fnc_check;
        ["an AI that no Zeus controls isn't", _targets arrayIntersect (_near + _far + _row), []] call autotest_fnc_checkEqual;

        call autotest_helper_fnc_placementDelete;
    }],

    ["Who counts as a player", {
        // AI units stand in for normal players, the player is the Zeus
        private _fnc_targets = { [_this] call storm_core_placement_fnc_getTargets };
        private _normal = [10, 0, 0] call autotest_helper_fnc_placementUnit;
        private _second = [20, 0, 0] call autotest_helper_fnc_placementUnit;
        ["condition: no Zeus yet", [allCurators, isNull getAssignedCuratorLogic player], [[], true]] call autotest_fnc_checkEqual;
        ["normal players count", [player, _normal] call _fnc_targets, [player, _normal]] call autotest_fnc_checkEqual;

        private _curator = (createGroup [sideLogic, true]) createUnit ["ModuleCurator_F", [0, 0, 0], [], 0, "NONE"];
        autotest_placementObjects pushBack _curator;
        player assignCurator _curator;
        ["condition: the player is a Zeus", [{ !isNull getAssignedCuratorLogic player }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;

        ["a Zeus next to a normal player doesn't count", [player, _normal] call _fnc_targets, [_normal]] call autotest_fnc_checkEqual;
        ["a Zeus alone counts", [player] call _fnc_targets, [player]] call autotest_fnc_checkEqual;
        ["damage makes no difference: a Zeus takes part like everyone else", [player] call storm_core_placement_fnc_isTarget] call autotest_fnc_check;
        ["also without stand-ins", [] call storm_core_placement_fnc_getTargets, [player]] call autotest_fnc_checkEqual;

        _second setVariable ["bis_fnc_moduleRemoteControl_owner", player];
        ["a unit that a Zeus controls doesn't count next to a normal player", [player, _normal, _second] call _fnc_targets, [_normal]] call autotest_fnc_checkEqual;
        ["it counts when the Zeus is alone", [player] call _fnc_targets, [player, _second]] call autotest_fnc_checkEqual;
        ["only once, even if it is in the list of players", [player, _second] call _fnc_targets, [player, _second]] call autotest_fnc_checkEqual;
        ["it never counts as a normal player", [_second, _normal] call _fnc_targets, [_normal]] call autotest_fnc_checkEqual;
        _second setVariable ["bis_fnc_moduleRemoteControl_owner", nil];
        ["released, it counts again", [player, _normal, _second] call _fnc_targets, [_normal, _second]] call autotest_fnc_checkEqual;

        _second hideObject true;
        ["a hidden unit doesn't count", [player, _normal, _second] call _fnc_targets, [_normal]] call autotest_fnc_checkEqual;
        _normal setVariable ["ace_spectator_isSet", true];
        ["a spectator is still there: nobody counts, not even the Zeus", [player, _normal] call _fnc_targets, []] call autotest_fnc_checkEqual;
        _normal setVariable ["ace_spectator_isSet", nil];

        // an AI unit, never the player
        _normal setDamage 1;
        [{ !alive _this }, 5, _normal] call autotest_fnc_waitFor;
        ["a dead normal player: nobody counts, not even the Zeus", [player, _normal] call _fnc_targets, []] call autotest_fnc_checkEqual;

        // the other suites need a game without a Zeus
        unassignCurator _curator;
        call autotest_helper_fnc_placementDelete;
        ["the Zeus is gone", [{ allCurators isEqualTo [] && { isNull getAssignedCuratorLogic player } }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
    }],

    ["Who takes part in the game", {
        private _fnc_isTarget = { [_this] call storm_core_placement_fnc_isTarget };
        ["the player", player call _fnc_isTarget] call autotest_fnc_check;

        private _unit = [10, 0, 0] call autotest_helper_fnc_placementUnit;
        ["a normal unit", _unit call _fnc_isTarget] call autotest_fnc_check;
        _unit setVariable ["bis_fnc_moduleRemoteControl_owner", player];
        ["a unit that a Zeus controls", _unit call _fnc_isTarget] call autotest_fnc_check;
        _unit setVariable ["bis_fnc_moduleRemoteControl_owner", nil];
        _unit setVariable ["ace_spectator_isSet", true];
        ["not a spectator", _unit call _fnc_isTarget, false] call autotest_fnc_checkEqual;
        _unit setVariable ["ace_spectator_isSet", nil];
        _unit hideObjectGlobal true;
        ["not a hidden unit", _unit call _fnc_isTarget, false] call autotest_fnc_checkEqual;
        _unit hideObjectGlobal false;
        _unit setDamage 1;
        ["not a dead one", _unit call _fnc_isTarget, false] call autotest_fnc_checkEqual;
        ["nothing", objNull call _fnc_isTarget, false] call autotest_fnc_checkEqual;

        {
            [_x + " is left out by its class", _x isKindOf ["VirtualMan_F", configFile >> "CfgVehicles"]] call autotest_fnc_check;
        } forEach ["HeadlessClient_F", "VirtualCurator_F", "VirtualSpectator_F"];

        call autotest_helper_fnc_placementDelete;
    }],

    ["Picking places", {
        // the finder returns these, whatever it is asked for, and writes down the question
        autotest_placementFound = [];
        autotest_placementAsked = [];
        autotest_placementInvalid = [];
        private _definition = createHashMapFromArray [
            ["findPlaces", { autotest_placementAsked pushBack _this; autotest_placementFound apply { [_x, "data"] } }],
            ["isValid",    { params ["_place"]; !(_place in autotest_placementInvalid) }]
        ];
        private _fnc_pick = {
            params ["_targets", "_active", "_time", ["_more", []]];
            private _request = createHashMapFromArray ([["count", 8], ["radius", 100], ["distanceMin", 10], ["lifeMin", 20], ["lifeMax", 20]] + _more);
            [_targets, _request, _active, _definition, _time] call storm_core_placement_fnc_selectPlaces
        };
        private _fnc_hasTwice = { private _places = _this apply { _x select 0 }; count _places isNotEqualTo count (_places arrayIntersect _places) };

        for "_i" from 0 to 29 do { autotest_placementFound pushBack ([(_i - 15) * 4, 40, 0] call autotest_helper_fnc_placementPlace) };
        private _close = [5, 0, 0] call autotest_helper_fnc_placementPlace;
        private _outside = [-150, 0, 0] call autotest_helper_fnc_placementPlace;
        autotest_placementFound append [_close, _outside];

        private _picked = [[player], [], 100] call _fnc_pick;
        ["a lone player gets all of them by default", count _picked, 8] call autotest_fnc_checkEqual;
        ["no place twice", _picked call _fnc_hasTwice, false] call autotest_fnc_checkEqual;
        ["the data of the finder is kept", _picked findIf { (_x select 1) isNotEqualTo "data" }, -1] call autotest_fnc_checkEqual;
        ["the time comes from the request", _picked findIf { (_x select 2) isNotEqualTo 120 }, -1] call autotest_fnc_checkEqual;
        ["the finder is asked once, for more than needed", autotest_placementAsked apply { [(_x select 0) distance2D player < 1, _x select 1, _x select 2] }, [[true, 100, 24]]] call autotest_fnc_checkEqual;
        autotest_placementAsked = [];
        [[player], [], 100, [["autotest_own", "value"]]] call _fnc_pick;
        ["it gets the request too, with the keys of the effect", (autotest_placementAsked select 0 select 3) getOrDefault ["autotest_own", ""], "value"] call autotest_fnc_checkEqual;

        // all that are allowed: 30, without the one that is too close and the one outside
        private _all = ([[player], [], 100, [["count", 100]]] call _fnc_pick) apply { _x select 0 };
        ["not closer than distanceMin, not outside of the radius", [count _all, _close in _all, _outside in _all], [30, false, false]] call autotest_fnc_checkEqual;

        private _half = [[player], [], 100, [["loneShare", 0.5]]] call _fnc_pick;
        ["loneShare: a lone player gets this part", count _half, 4] call autotest_fnc_checkEqual;
        private _group = [player] + ([[3, 0, 0], [-3, 0, 0], [0, 3, 0]] apply { _x call autotest_helper_fnc_placementUnit });
        ["loneShare: a group of 4 gets all of them", count ([_group, [], 100, [["loneShare", 0.5]]] call _fnc_pick), 8] call autotest_fnc_checkEqual;

        ["they stay while their time runs", [[player], _picked, 119] call _fnc_pick, _picked] call autotest_fnc_checkEqual;
        private _later = [[player], _picked, 120] call _fnc_pick;
        ["after their time, others take over", [count _later, _later findIf { (_x select 2) isNotEqualTo 140 }], [8, -1]] call autotest_fnc_checkEqual;

        autotest_placementInvalid = [_picked select 0 select 0];
        private _valid = ([[player], _picked, 110] call _fnc_pick) select { (_x select 2) isEqualTo 120 };
        ["one that isn't valid any more is dropped", _valid, _picked select [1, 7]] call autotest_fnc_checkEqual;
        autotest_placementInvalid = [];

        // the third one ends last
        private _times = [130, 110, 150, 120];
        private _active = _times apply { [autotest_placementFound select (_times find _x), "data", _x] };
        ["fewer are wanted: the ones that end soonest go", ([[player], _active, 100, [["count", 2]]] call _fnc_pick) apply { _x select 2 }, [150, 130]] call autotest_fnc_checkEqual;
        ["none are wanted", [[player], _active, 100, [["count", 0]]] call _fnc_pick, []] call autotest_fnc_checkEqual;

        // few places, and most of them are active already
        autotest_placementFound = autotest_placementFound select [0, 5];
        private _few = [[player], _active, 100] call _fnc_pick;
        ["too few places: each of them once", [count _few, _few call _fnc_hasTwice], [5, false]] call autotest_fnc_checkEqual;

        // a second area
        private _areas = ["areas", [[[0, 0, 0], 100], [[-150, 0, 0], 30]]];
        autotest_placementFound = [_outside];
        autotest_placementAsked = [];
        private _second = [[player], [], 100, [_areas]] call _fnc_pick;
        ["a second area: its places count too", _second apply { _x select 0 }, [_outside]] call autotest_fnc_checkEqual;
        ["the finder is asked for each area", autotest_placementAsked apply { _x select 1 }, [100, 30]] call autotest_fnc_checkEqual;
        ["a place there stays", [[player], _second, 110, [_areas]] call _fnc_pick, _second] call autotest_fnc_checkEqual;
        autotest_placementFound = [];
        ["without the area it is dropped", [[player], _second, 110] call _fnc_pick, []] call autotest_fnc_checkEqual;

        // margin: 120 m away with a radius of 100
        private _behind = [[[120, 0, 0] call autotest_helper_fnc_placementPlace, "data", 200]];
        ["margin: without one, a place outside of the radius is dropped", [[player], _behind, 100] call _fnc_pick, []] call autotest_fnc_checkEqual;
        ["margin: with one, it stays", [[player], _behind, 100, [["margin", 1.3]]] call _fnc_pick, _behind] call autotest_fnc_checkEqual;
        autotest_placementFound = [_behind select 0 select 0];
        ["margin: a new one isn't picked there", [[player], [], 100, [["margin", 1.3]]] call _fnc_pick, []] call autotest_fnc_checkEqual;
        call autotest_helper_fnc_placementDelete;

        // two groups 130 m apart, both near the places in between: neither takes the places of the other
        private _west = [-65, 0, 0] call autotest_helper_fnc_placementUnit;
        private _east = [65, 0, 0] call autotest_helper_fnc_placementUnit;
        autotest_placementFound = [];
        // none of them is exactly in the middle
        for "_i" from 0 to 39 do { autotest_placementFound pushBack ([-101 + _i * 5, 20, 0] call autotest_helper_fnc_placementPlace) };
        private _more = [["count", 3], ["lifeMin", 1000], ["lifeMax", 1000]];
        private _list = [[_west, _east], [], 0, _more] call _fnc_pick;
        private _ofWest = { (_x select 0) distance2D _west < (_x select 0) distance2D _east } count _list;
        ["two lone players, 3 places each", [count _list, _ofWest], [6, 3]] call autotest_fnc_checkEqual;
        private _isStable = true;
        for "_t" from 1 to 10 do {
            private _order = [[_west, _east], [_east, _west]] select (_t % 2);
            private _next = [_order, _list, _t, _more] call _fnc_pick;
            if ( _next isNotEqualTo _list ) then { _isStable = false };
        };
        ["they stay put while their time runs", _isStable] call autotest_fnc_check;

        call autotest_helper_fnc_placementDelete;
        autotest_placementFound = nil;
        autotest_placementAsked = nil;
        autotest_placementInvalid = nil;
    }],

    ["Places ahead of someone who moves", {
        autotest_placementFound = [];
        autotest_placementAsked = [];
        private _definition = createHashMapFromArray [
            ["findPlaces", { autotest_placementAsked pushBack (_this select 0); autotest_placementFound apply { [_x, "data"] } }],
            ["isValid",    { true }]
        ];
        private _fnc_pick = {
            params ["_targets", "_active", ["_more", []]];
            autotest_placementAsked = [];
            private _request = createHashMapFromArray ([["count", 3], ["radius", 20], ["groupRadius", 5], ["distanceMin", 0], ["lifeMin", 1000], ["lifeMax", 1000]] + _more);
            [_targets, _request, _active, _definition, 0] call storm_core_placement_fnc_selectPlaces
        };
        private _lead = [["leadTime", 2.5]];

        // an AI in a car, which drives away from the player
        private _driver = [45, 0, 0] call autotest_helper_fnc_placementUnit;
        private _car = createVehicle ["C_Offroad_01_F", (getPosATL player) vectorAdd [40, 0, 0], [], 0, "CAN_COLLIDE"];
        _car setDir 90;
        _driver moveInDriver _car;
        private _other = [40, -60, 0] call autotest_helper_fnc_placementUnit;
        [{ _this setVelocity [10, 0, 0]; (velocity _this select 0) > 7 }, 5, _car] call autotest_fnc_waitFor;

        // in one go: the car moves on
        private _speed = 0;
        private _results = createHashMap;
        isNil {
            private _velocity = velocity _car;
            _speed = _velocity select 0;
            private _now = getPosASL _driver;
            private _later = _now vectorAdd [2.5 * _speed, 2.5 * (_velocity select 1), 0];
            private _behind = [_now vectorAdd [-15, 0, 0], "behind", 1000];
            private _front = [_later vectorAdd [15, 0, 0], "front", 1000];

            _results set ["kept", ([[_driver], [_behind, _front], _lead] call _fnc_pick) apply { _x select 1 }];
            _results set ["asked", (autotest_placementAsked param [0, [0, 0, 0]]) distance2D _later];
            _results set ["keptWithout", ([[_driver], [_behind, _front]] call _fnc_pick) apply { _x select 1 }];
            _results set ["askedWithout", (autotest_placementAsked param [0, [0, 0, 0]]) distance2D _now];

            // new ones: only those around the later place
            autotest_placementFound = [_now vectorAdd [-15, 0, 0], _later vectorAdd [15, 0, 0]];
            _results set ["new", ([[_driver], [], _lead] call _fnc_pick) apply { _x select 0 }];
            _results set ["newWithout", ([[_driver], []] call _fnc_pick) apply { _x select 0 }];
            _results set ["places", +autotest_placementFound];

            // three places of someone who stands near the later place: they count for the car too
            _other setPosASL (_later vectorAdd [0, 14, 0]);
            private _theirs = [-1, 0, 1] apply { [_later vectorAdd [_x, 16, 0], "other", 1000] };
            autotest_placementFound = [-3, 0, 3] apply { _now vectorAdd [_x, -3, 0] };
            _results set ["shared", ([[_driver, _other], _theirs, _lead] call _fnc_pick) apply { _x select 1 }];
            _results set ["sharedWithout", count ([[_driver, _other], _theirs] call _fnc_pick)];

            autotest_placementFound = [];
            [[_other], [], _lead] call _fnc_pick;
            _results set ["askedStanding", (autotest_placementAsked param [0, [0, 0, 0]]) distance2D _other];
        };
        ["condition: the car drives", _speed > 5, _speed] call autotest_fnc_check;
        ["leadTime: what is ahead stays, what is behind goes", _results get "kept", ["front"]] call autotest_fnc_checkEqual;
        ["leadTime: the finder is asked for the place after this time", _results get "asked" < 0.2, _results get "asked"] call autotest_fnc_check;
        ["without it, the place of now counts", _results get "keptWithout", ["behind"]] call autotest_fnc_checkEqual;
        ["without it, the finder is asked for the place of now", _results get "askedWithout" < 0.2, _results get "askedWithout"] call autotest_fnc_check;
        ["leadTime: a new one is ahead", _results get "new", [_results get "places" select 1]] call autotest_fnc_checkEqual;
        ["without it, a new one is near the place of now", _results get "newWithout", [_results get "places" select 0]] call autotest_fnc_checkEqual;
        ["leadTime: places of others count around the later place", _results get "shared", ["other", "other", "other"]] call autotest_fnc_checkEqual;
        ["without it, they are too far away to count", _results get "sharedWithout", 6] call autotest_fnc_checkEqual;
        ["leadTime: nothing changes for someone who stands", _results get "askedStanding" < 0.2, _results get "askedStanding"] call autotest_fnc_check;

        _car deleteVehicleCrew _driver;
        deleteVehicle _car;
        call autotest_helper_fnc_placementDelete;
        autotest_placementFound = nil;
        autotest_placementAsked = nil;
    }],

    ["Groups of another size, and one place after the other", {
        autotest_placementFound = [];
        autotest_placementAsked = [];
        // none of them is exactly in the middle
        for "_i" from 0 to 39 do { autotest_placementFound pushBack ([-101 + _i * 5, 20, 0] call autotest_helper_fnc_placementPlace) };
        private _definition = createHashMapFromArray [
            ["findPlaces", { autotest_placementAsked pushBack [_this select 1, _this select 2]; autotest_placementFound apply { [_x, "data"] } }],
            ["isValid",    { true }]
        ];
        private _fnc_pick = {
            params ["_targets", "_active", "_time", ["_more", []]];
            autotest_placementAsked = [];
            private _request = createHashMapFromArray ([["count", 3], ["radius", 100], ["distanceMin", 10], ["lifeMin", 1000], ["lifeMax", 1000]] + _more);
            [_targets, _request, _active, _definition, _time] call storm_core_placement_fnc_selectPlaces
        };

        // two players 80 m apart
        private _west = [-40, 0, 0] call autotest_helper_fnc_placementUnit;
        private _east = [40, 0, 0] call autotest_helper_fnc_placementUnit;
        private _both = [_west, _east];
        ["groupRadius: without it, the radius counts and they share their places", count ([_both, [], 0] call _fnc_pick), 3] call autotest_fnc_checkEqual;

        // only the places at both ends: each is within the radius of one of them, and too far away for the other
        private _small = [["groupRadius", 50]];
        private _everywhere = autotest_placementFound;
        autotest_placementFound = (_everywhere select [0, 9]) + (_everywhere select [33, 7]);
        private _apart = [_both, [], 0, _small] call _fnc_pick;
        private _ofWest = { (_x select 0) distance2D _west < (_x select 0) distance2D _east } count _apart;
        ["groupRadius: with a smaller one, each has places of its own", [count _apart, _ofWest], [6, 3]] call autotest_fnc_checkEqual;
        ["groupRadius: the places are still picked within the radius", autotest_placementAsked, [[100, 9], [100, 9]]] call autotest_fnc_checkEqual;

        // only the places in the middle, within the radius of both
        autotest_placementFound = _everywhere select [11, 19];
        private _shared = [_both, [], 0, _small] call _fnc_pick;
        ["groupRadius: places near both count for both", count _shared, 3] call autotest_fnc_checkEqual;
        ["groupRadius: and no more are looked for", autotest_placementAsked, [[100, 9]]] call autotest_fnc_checkEqual;

        // one of the two groups is always the first in the loop
        private _ofOne = _everywhere select [11, 3] apply { [_x, "data", 1000] };
        private _ofOther = _everywhere select [27, 3] apply { [_x, "data", 1000] };
        ["groupRadius: what a group keeps counts for the other one", [_ofOne, _ofOther] apply { [_both, _x, 1, _small] call _fnc_pick }, [_ofOne, _ofOther]] call autotest_fnc_checkEqual;
        ["groupRadius: too many near both, but not too many of their own: all stay", count ([_both, _ofOne + _ofOther, 1, _small] call _fnc_pick), 6] call autotest_fnc_checkEqual;

        // a lone player may have 1 and a group of 4 may have 3. The lone one loses 2 of 3 places, so the others get 2
        private _four = [_east] + ([[40, 3, 0], [40, -3, 0], [43, 0, 0]] apply { _x call autotest_helper_fnc_placementUnit });
        private _afterTrim = [[_west] + _four, _ofOne, 1, _small + [["loneShare", 0.34]]] call _fnc_pick;
        ["groupRadius: places that were just dropped don't count", [count _afterTrim, count (_afterTrim arrayIntersect _ofOne)], [3, 1]] call autotest_fnc_checkEqual;
        autotest_placementFound = _everywhere;

        // adding
        private _more = [["count", 5], ["stepMax", 2]];
        private _sizes = [];
        private _asked = [];
        private _list = [];
        for "_t" from 1 to 4 do {
            _list = [[_west], _list, _t, _more] call _fnc_pick;
            _sizes pushBack count _list;
            _asked pushBack (autotest_placementAsked apply { _x select 1 });
        };
        ["stepMax: a group gets no more than this in each run", _sizes, [2, 4, 5, 5]] call autotest_fnc_checkEqual;
        ["stepMax: and no more are looked for", _asked, [[6], [6], [3], []]] call autotest_fnc_checkEqual;
        ["stepMax: it counts for each group", count ([_both, [], 0, _more + [["groupRadius", 50]]] call _fnc_pick), 4] call autotest_fnc_checkEqual;

        // trimming. The times are mixed up, so the order of the list can't help
        private _times = [1300, 1100, 1500, 1200, 1400];
        private _active = _times apply { [autotest_placementFound select (_times find _x), "data", _x] };
        private _fnc_times = { private _ends = _this apply { _x select 2 }; _ends sort true; _ends };
        private _less = [["count", 1], ["stepMax", 2]];
        private _first = [[_west], _active, 10, _less] call _fnc_pick;
        ["stepMax: too many, the ones that end soonest go first", _first call _fnc_times, [1300, 1400, 1500]] call autotest_fnc_checkEqual;
        private _second = [[_west], _first, 11, _less] call _fnc_pick;
        ["stepMax: the next ones go in the next run", _second call _fnc_times, [1500]] call autotest_fnc_checkEqual;
        ["stepMax: then it stays", [[_west], _second, 12, _less] call _fnc_pick, _second] call autotest_fnc_checkEqual;
        ["stepMax: without it, all of them go at once", ([[_west], _active, 10, [["count", 1]]] call _fnc_pick) call _fnc_times, [1500]] call autotest_fnc_checkEqual;
        ["stepMax: places whose time is up don't wait for it", ([[_west], _active, 1450, [["count", 0], ["stepMax", 1]]] call _fnc_pick) call _fnc_times, []] call autotest_fnc_checkEqual;

        call autotest_helper_fnc_placementDelete;
        autotest_placementFound = nil;
        autotest_placementAsked = nil;
    }],

    ["Many groups next to each other", {
        // 6 lone players in a row, 30 m apart: a group each, but every place is within the radius of several of them
        private _targets = [-75, -45, -15, 15, 45, 75] apply { [_x, 0, 0] call autotest_helper_fnc_placementUnit };
        autotest_placementFound = [];
        // none of them is exactly in the middle between two players
        for "_i" from 0 to 80 do {
            { autotest_placementFound pushBack ([-201 + _i * 5, _x, 0] call autotest_helper_fnc_placementPlace) } forEach [20, -20];
        };
        private _definition = createHashMapFromArray [
            ["findPlaces", { autotest_placementFound apply { [_x, "data"] } }],
            ["isValid",    { true }]
        ];
        private _request = createHashMapFromArray [
            ["count", 5], ["stepMax", 1], ["radius", 100], ["groupRadius", 20], ["distanceMin", 10], ["lifeMin", 1000], ["lifeMax", 1000]
        ];
        ["each player is a group", count ([_targets, 20] call storm_core_placement_fnc_groupTargets), 6] call autotest_fnc_checkEqual;
        private _fnc_near = {
            params ["_list", "_unit"];
            { (_x select 0) distance2D _unit <= 100 } count _list
        };

        private _list = [];
        private _tooMany = [];
        private _lost = 0;
        private _runs = 0;
        // 5 runs are enough, one more shows that nothing changes
        for "_t" from 1 to 20 do {
            private _next = [_targets, _request, _list, _definition, _t] call storm_core_placement_fnc_selectPlaces;
            _lost = _lost + count (_list - _next);
            {
                private _place = _x select 0;
                private _distances = _targets apply { _x distance2D _place };
                private _near = [_list, _targets select (_distances find selectMin _distances)] call _fnc_near;
                if ( _near >= 5 ) then { _tooMany pushBack [_t, _place, _near] };
            } forEach (_next - _list);
            if ( _next isEqualTo _list ) then { break };
            _list = _next;
            _runs = _t;
        };
        ["it comes to an end", _runs <= 5, _runs] call autotest_fnc_check;
        ["nobody gets a new place with 5 within the radius", _tooMany, []] call autotest_fnc_checkEqual;
        ["no place is lost on the way", _lost, 0] call autotest_fnc_checkEqual;
        private _counts = _targets apply { [_list, _x] call _fnc_near };
        ["at least 5 within the radius of everyone", selectMin _counts >= 5, _counts] call autotest_fnc_check;
        ["far fewer than 5 for each of the 6", count _list <= 15, count _list] call autotest_fnc_check;

        private _isStable = true;
        for "_t" from 21 to 40 do {
            private _order = +_targets;
            if ( _t % 2 isEqualTo 0 ) then { reverse _order };
            if ( ([_order, _request, _list, _definition, _t] call storm_core_placement_fnc_selectPlaces) isNotEqualTo _list ) then { _isStable = false };
        };
        ["then it stays like this", _isStable] call autotest_fnc_check;

        call autotest_helper_fnc_placementDelete;
        autotest_placementFound = nil;
    }],

    ["Sending the list", {
        [] call autotest_helper_fnc_placementRegister;
        autotest_placementEvents = [];
        private _handler = ["storm_core_placement_changes", {
            params ["_type", "", "_changes", "_gone"];
            if ( _type isEqualTo TYPE ) then { autotest_placementEvents pushBack [_changes, _gone] };
        }] call CBA_fnc_addEventHandler;
        private _fnc_tick = { [TYPE] call storm_core_placement_fnc_serverTick };
        private _fnc_answer = { ([TYPE] call autotest_helper_fnc_placementAnswer) select 1 };
        private _first  = [[[10, 0, 0] call autotest_helper_fnc_placementPlace, 1]];
        private _second = _first + [[[20, 0, 0] call autotest_helper_fnc_placementPlace, 2]];
        // what is sent: [[number in the list, entry] for each changed or new one, numbers of those that are gone]
        private _add1 = [[[0, _first select 0]], []];
        private _add2 = [[[1, _second select 1]], []];

        autotest_placementNeeded = false;
        autotest_placementList = _first;
        [TYPE] call storm_core_placement_fnc_startLoop;
        ["not needed: no loop", TYPE in storm_core_placement_server, false] call autotest_fnc_checkEqual;
        call _fnc_tick;
        ["a tick without a loop does nothing", autotest_placementEvents, []] call autotest_fnc_checkEqual;

        autotest_placementNeeded = true;
        [TYPE] call storm_core_placement_fnc_startLoop;
        ["needed: the loop runs", TYPE in storm_core_placement_server] call autotest_fnc_check;
        ["the first tick is at once", autotest_placementEvents, [_add1]] call autotest_fnc_checkEqual;
        ["late joiners get it", call _fnc_answer, _first] call autotest_fnc_checkEqual;
        ["nothing can interrupt a tick", autotest_placementSuspend, false] call autotest_fnc_checkEqual;
        private _handle = (storm_core_placement_server get TYPE) get "handle";
        [TYPE] call storm_core_placement_fnc_startLoop;
        ["a second start changes nothing", (storm_core_placement_server get TYPE) get "handle", _handle] call autotest_fnc_checkEqual;

        call _fnc_tick;
        ["the same list isn't sent again", count autotest_placementEvents, 1] call autotest_fnc_checkEqual;

        autotest_placementList = _second;
        ["a change is sent by the loop", [{ count autotest_placementEvents isEqualTo 2 }, 4] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 2.5;
        ["only what is new, and only once", autotest_placementEvents, [_add1, _add2]] call autotest_fnc_checkEqual;
        ["late joiners get all of it", call _fnc_answer, _second] call autotest_fnc_checkEqual;

        autotest_placementList = [];
        call _fnc_tick;
        ["what is gone is sent too, the last one first", autotest_placementEvents, [_add1, _add2, [[], [1, 0]]]] call autotest_fnc_checkEqual;
        ["late joiners get nothing any more", call _fnc_answer, []] call autotest_fnc_checkEqual;
        ["the loop stays while the type is needed", TYPE in storm_core_placement_server] call autotest_fnc_check;
        call _fnc_tick;
        ["nothing to send", count autotest_placementEvents, 3] call autotest_fnc_checkEqual;
        ["not stopped yet", "stop" in autotest_placementCalls, false] call autotest_fnc_checkEqual;

        autotest_placementNeeded = false;
        ["the loop ends by itself", [{ !(TYPE in storm_core_placement_server) }, 4] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 2.5;
        ["the effect cleans up once", { _x isEqualTo "stop" } count autotest_placementCalls, 1] call autotest_fnc_checkEqual;

        ["storm_core_placement_changes", _handler] call CBA_fnc_removeEventHandler;
        autotest_placementEvents = nil;
        call autotest_helper_fnc_placementUnregister;
    }],

    ["Changes from the server to a client", {
        [] call autotest_helper_fnc_placementRegister;
        private _fnc_server = { (storm_core_placement_server get TYPE) get "sent" };
        private _fnc_client = { (storm_core_placement_client getOrDefault [TYPE, createHashMap]) getOrDefault ["list", []] };
        private _fnc_send = {
            autotest_placementList = _this;
            [TYPE] call storm_core_placement_fnc_serverTick;
        };
        private _fnc_texts = { private _texts = _this apply { str _x }; _texts sort true; _texts };

        // positions and objects
        autotest_placementObjects = [];
        for "_i" from 1 to 4 do {
            autotest_placementObjects pushBack createVehicle ["Land_HelipadEmpty_F", (getPosATL player) vectorAdd [_i * 3, 20, 0], [], 0, "CAN_COLLIDE"];
        };
        private _pool = +autotest_placementObjects;
        for "_i" from 1 to 8 do { _pool pushBack ([_i * 5, 10, 0] call autotest_helper_fnc_placementPlace) };
        [TYPE] call storm_core_placement_fnc_startLoop;

        // new ones, lost ones and other values at the same place, in any order
        private _unlike = 0;
        private _wrong = 0;
        for "_i" from 1 to 200 do {
            private _list = (_pool select { random 1 < 0.6 }) apply { [_x, floor random 3] };
            _list = _list call BIS_fnc_arrayShuffle;
            isNil {
                _list call _fnc_send;
                if ( (call _fnc_client) isNotEqualTo (call _fnc_server) ) then { _unlike = _unlike + 1 };
                if ( ((call _fnc_client) call _fnc_texts) isNotEqualTo (_list call _fnc_texts) ) then { _wrong = _wrong + 1 };
            };
        };
        ["after each of 200 changes the client has the list of the server", _unlike, 0] call autotest_fnc_checkEqual;
        ["and it is the list that the effect wants", _wrong, 0] call autotest_fnc_checkEqual;
        private _shown = keys ((storm_core_placement_client getOrDefault [TYPE, createHashMap]) getOrDefault ["shown", createHashMap]);
        private _keys = (call _fnc_client) apply { [_x select 0] call storm_core_placement_fnc_getKey };
        _shown sort true;
        _keys sort true;
        ["every place is shown once", _shown, _keys] call autotest_fnc_checkEqual;

        // this machine as a client that has just joined: no list, and it knows no change
        private _fnc_forget = {
            storm_core_placement_received deleteAt TYPE;
            [TYPE, []] call storm_core_placement_fnc_receiveList;
        };
        private _fnc_entry = { [[_this * 5, 10, 0] call autotest_helper_fnc_placementPlace, _this] };
        private _first  = [1, 2, 3] apply { _x call _fnc_entry };
        private _second = [2, 3, 4] apply { _x call _fnc_entry };
        private _third  = [3, 4, 5] apply { _x call _fnc_entry };

        isNil {
            _first call _fnc_send;
            call _fnc_forget;
            [] call storm_core_placement_fnc_requestAll;
            ["a late joiner asks and gets the whole list", call _fnc_client, call _fnc_server] call autotest_fnc_checkEqual;
            _second call _fnc_send;
            ["then it gets the changes", [call _fnc_client, count call _fnc_client], [call _fnc_server, 3]] call autotest_fnc_checkEqual;

            call _fnc_forget;
            _first call _fnc_send;
            ["a change before the whole list: it asks, and nothing is missing", [call _fnc_client, count call _fnc_client], [call _fnc_server, 3]] call autotest_fnc_checkEqual;

            private _revision = storm_core_placement_received get TYPE;
            [TYPE, _revision, [[3, 9 call _fnc_entry]], [0]] call storm_core_placement_fnc_receiveChanges;
            ["a change that is already in the list does nothing", call _fnc_client, call _fnc_server] call autotest_fnc_checkEqual;

            // the answer is on its way, and a change that isn't in it overtakes it
            private _answer = [[TYPE, _revision, +(call _fnc_server)]];
            call _fnc_forget;
            storm_core_placement_isWaiting = true;
            _second call _fnc_send;
            ["a change that overtakes the whole list waits", call _fnc_client, []] call autotest_fnc_checkEqual;
            [_answer] call storm_core_placement_fnc_receiveAll;
            ["after the answer nothing is missing", [call _fnc_client, count call _fnc_client], [call _fnc_server, 3]] call autotest_fnc_checkEqual;

            [_answer] call storm_core_placement_fnc_receiveAll;
            ["an old answer does nothing", call _fnc_client, call _fnc_server] call autotest_fnc_checkEqual;
            _third call _fnc_send;
            ["and the next change fits", [call _fnc_client, count call _fnc_client], [call _fnc_server, 3]] call autotest_fnc_checkEqual;
        };
        ["it waits for no answer", storm_core_placement_isWaiting, false] call autotest_fnc_checkEqual;

        // the end, and the next storm
        autotest_placementNeeded = false;
        isNil {
            [] call _fnc_send;
            call _fnc_forget;
            [] call storm_core_placement_fnc_requestAll;
        };
        ["after the end a late joiner has nothing", [call _fnc_client, TYPE in storm_core_placement_client], [[], false]] call autotest_fnc_checkEqual;
        autotest_placementNeeded = true;
        autotest_placementList = _first;
        isNil { [TYPE] call storm_core_placement_fnc_startLoop };
        ["it gets the list of the next loop", [call _fnc_client, count call _fnc_client], [call _fnc_server, 3]] call autotest_fnc_checkEqual;
        autotest_placementNeeded = false;
        isNil { [] call _fnc_send };

        call autotest_helper_fnc_placementDelete;
        call autotest_helper_fnc_placementUnregister;
        autotest_placementObjects = nil;
    }, 60],

    ["Showing places on the client", {
        // -1: the effect doesn't want to show it
        [[
            ["getState", { params ["_entry"]; if ( (_entry select 1) < 0 ) exitWith { [] }; [_entry select 1] }]
        ]] call autotest_helper_fnc_placementRegister;
        private _fnc_receive = {
            private _list = _this;
            // in one go, like an event: the loop must not run in the middle
            isNil {
                autotest_placementCalls = [];
                [TYPE, _list] call storm_core_placement_fnc_receiveList;
            };
            autotest_placementCalls
        };
        private _near = [10, 0, 0] call autotest_helper_fnc_placementPlace;
        private _far  = [500, 0, 0] call autotest_helper_fnc_placementPlace;
        private _object = createVehicle ["Land_HelipadEmpty_F", (getPosATL player) vectorAdd [0, 20, 0], [], 0, "CAN_COLLIDE"];
        autotest_placementObjects = [_object];

        ["an empty list starts nothing", [[] call _fnc_receive, TYPE in storm_core_placement_client], [[], false]] call autotest_fnc_checkEqual;

        ["positions and objects near the camera are shown at once", [[_near, 1], [_far, 2], [_object, 3]] call _fnc_receive, [["show", 1], ["show", 3]]] call autotest_fnc_checkEqual;
        private _keys = keys ((storm_core_placement_client get TYPE) get "shown");
        ["their keys", count _keys isEqualTo 2 && { (str _near) in _keys } && { (str getPosWorld _object) in _keys }, _keys] call autotest_fnc_check;
        ["the same list changes nothing", [[_near, 1], [_far, 2], [_object, 3]] call _fnc_receive, []] call autotest_fnc_checkEqual;
        ["a changed place is shown anew", [[_near, 4], [_far, 2], [_object, 3]] call _fnc_receive, [["hide", 1], ["show", 4]]] call autotest_fnc_checkEqual;
        ["the effect can hide one", [[_near, 4], [_far, 2], [_object, -1]] call _fnc_receive, [["hide", 3]]] call autotest_fnc_checkEqual;
        ["a place that left the list is hidden", [[_far, 2], [_object, -1]] call _fnc_receive, [["hide", 4]]] call autotest_fnc_checkEqual;
        ["the loop stays while there is a list", TYPE in storm_core_placement_client] call autotest_fnc_check;

        // the list stays, but the far place comes within reach. The player stays too: a fall could kill them
        autotest_placementCalls = [];
        (storm_core_placement_types get TYPE) set ["viewDistance", 1000];
        ["the loop shows what comes within reach", [{ autotest_placementCalls isEqualTo [["show", 2]] }, 3] call autotest_fnc_waitFor, autotest_placementCalls] call autotest_fnc_check;
        (storm_core_placement_types get TYPE) set ["viewDistance", 200];
        ["and hides it again", [{ autotest_placementCalls isEqualTo [["show", 2], ["hide", 2]] }, 3] call autotest_fnc_waitFor, autotest_placementCalls] call autotest_fnc_check;

        [[_object, 5]] call _fnc_receive;
        deleteVehicle _object;
        ["an object that is gone is hidden", [{ ["hide", 5] in autotest_placementCalls }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;

        autotest_placementKeep = true;
        [] call _fnc_receive;
        ["the effect can keep the loop", TYPE in storm_core_placement_client] call autotest_fnc_check;
        autotest_placementKeep = false;
        ["then it ends by itself", [{ !(TYPE in storm_core_placement_client) }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;

        [[_near, 1]] call _fnc_receive;
        ["an empty list ends it at once", [[] call _fnc_receive, TYPE in storm_core_placement_client], [[["hide", 1]], false]] call autotest_fnc_checkEqual;

        call autotest_helper_fnc_placementUnregister;
        autotest_placementObjects = nil;
    }]
]
