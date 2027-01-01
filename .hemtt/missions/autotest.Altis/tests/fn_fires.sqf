/*
* Author: Zorn
* The effect "fires": presets, what the server asks for, the places it finds, the lights on the client and the cleanup.
* How places are chosen and sent is tested in the suite "placement". What the fires look like is nothing a test can tell.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["fires"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

// lights of the fires that exist right now
autotest_helper_fnc_firesLights = {
    { !isNull (_x select 0) } count values (missionNamespace getVariable ["storm_sfx_fires_lights", createHashMap])
};

// how many fires the client shows, and which ones burn for the server
autotest_helper_fnc_firesShown = {
    count ((storm_core_placement_client getOrDefault ["fires", createHashMap]) getOrDefault ["shown", createHashMap])
};
autotest_helper_fnc_firesActive = {
    (storm_core_placement_server getOrDefault ["fires", createHashMap]) getOrDefault ["active", []]
};

autotest_helper_fnc_checkNoFires = {
    ["no loop on the server", [{ !("fires" in storm_core_placement_server) }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
    // the light fades for 6 seconds
    ["no loop on the client", [{ !("fires" in storm_core_placement_client) }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
    ["no JIP event left", isNil { cba_events_eventNamespaceJIP getVariable "storm_core_placement_list_fires" }] call autotest_fnc_check;
    private _variables = allVariables missionNamespace select {
        (_x select [0, 16]) == "storm_sfx_fires_" && { !("_fnc_" in toLowerANSI _x) } && { !isNil { missionNamespace getVariable _x } }
    };
    ["no variable left", _variables, []] call autotest_fnc_checkEqual;
    ["no particle source left", [{ allMissionObjects "#particlesource" isEqualTo [] }, 2] call autotest_fnc_waitFor, allMissionObjects "#particlesource"] call autotest_fnc_check;
    ["no light left", [{ allMissionObjects "#lightpoint" isEqualTo [] }, 2] call autotest_fnc_waitFor, allMissionObjects "#lightpoint"] call autotest_fnc_check;
};

[
    ["Presets", {
        private _names = "getText (_x >> 'effect') == 'fires' && { getNumber (_x >> 'scope') == 2 }" configClasses (configFile >> "CfgStorm_EffectPresets");
        _names = _names apply { configName _x };
        _names sort true;
        ["all presets", _names, ["storm_sfx_fires_Firestorm", "storm_sfx_fires_Wildfire"]] call autotest_fnc_checkEqual;

        {
            private _values = [_x] call storm_sfx_fires_fnc_getValues;
            private _numbers = ["maxfires", "plantshare", "largeshare", "radius", "distancemin", "lifemin", "lifemax"];
            [_x + ": all numbers are numbers", _numbers select { !((_values getOrDefault [_x, ""]) isEqualType 0) }, []] call autotest_fnc_checkEqual;
            [_x + ": burns for 1 to 5 minutes", [_values get "lifemin", _values get "lifemax"], [60, 300]] call autotest_fnc_checkEqual;
        } forEach _names;

        storm_core_classCache set ["cfgstorm_effectpresets/autotest_other", createHashMapFromArray [["classname", "autotest_other"], ["scope", 2], ["effect", "sound"]]];
        ["a preset of another effect is rejected", count (["autotest_other"] call storm_sfx_fires_fnc_getValues), 0] call autotest_fnc_checkEqual;

        private _wrong = [];
        for "_kind" from 0 to 3 do {
            private _sources = [getPosASL player, _kind] call storm_sfx_fires_fnc_createFire;
            if ( _sources isEqualTo [] || { objNull in _sources } ) then { _wrong pushBack _kind };
            deleteVehicle _sources;
        };
        ["every kind of fire has its sources", _wrong, []] call autotest_fnc_checkEqual;
        private _cloudlets = ["Flames", "Flames_Low", "Flames_Tree", "Flames_Bush", "Glow", "Glow_Small", "Smoke", "Sparks", "Embers"] apply { "storm_sfx_fires_" + _x };
        ["every cloudlet exists", _cloudlets select { getNumber (configFile >> "CfgCloudlets" >> _x >> "interval") <= 0 }, []] call autotest_fnc_checkEqual;
    }],

    ["What is wanted", {
        private _fnc_values = { ["storm_sfx_fires_" + _this] call storm_sfx_fires_fnc_getValues };
        private _fnc_request = {
            params ["_firestorm", "_wildfire"];
            storm_sfx_fires_slots = createHashMapFromArray [
                ["autotest_a", ["storm_sfx_fires_Firestorm", "Firestorm" call _fnc_values, _firestorm]],
                ["autotest_b", ["storm_sfx_fires_Wildfire", "Wildfire" call _fnc_values, _wildfire]]
            ];
            private _request = [] call storm_sfx_fires_fnc_getRequest;
            ["count", "radius", "groupRadius", "distanceMin"] apply { _request getOrDefault [_x, -1] }
        };
        ["the preset with the most fires counts: Firestorm", [1, 1] call _fnc_request, [10, 300, 150, 50]] call autotest_fnc_checkEqual;
        ["the preset with the most fires counts: Wildfire", [0.5, 1] call _fnc_request, [6, 120, 60, 20]] call autotest_fnc_checkEqual;
        ["a weak storm has one fire", [0.01, 0] call _fnc_request, [1, 300, 150, 50]] call autotest_fnc_checkEqual;
        ["none at intensity 0", [0, 0] call _fnc_request, [-1, -1, -1, -1]] call autotest_fnc_checkEqual;
        storm_sfx_fires_slots = nil;
        ["none without a storm", count ([] call storm_sfx_fires_fnc_getRequest), 0] call autotest_fnc_checkEqual;
    }],

    ["Places", {
        // places for fires of one kind around the player
        private _fnc_find = {
            params ["_center", "_radius", "_distanceMin", "_largeShare", "_plantShare"];
            private _request = createHashMapFromArray [["distanceMin", _distanceMin], ["largeShare", _largeShare], ["plantShare", _plantShare]];
            [_center, _radius, 30, _request] call storm_sfx_fires_fnc_findPlaces
        };

        private _large = [getPosATL player, 300, 50, 1, 0] call _fnc_find;
        ["large fires are found, not more than asked for", _large isNotEqualTo [] && { count _large <= 30 }, count _large] call autotest_fnc_check;
        private _wrong = _large select {
            _x params ["_position", "_kind"];
            private _distance = player distance2D _position;
            _distance < 49 || { _distance > 301 } || { _kind isNotEqualTo 1 } || { surfaceIsWater _position } || { abs ((_position select 2) - getTerrainHeightASL _position) > 0.1 }
        };
        ["large fires: on the ground, between the two distances", _wrong, []] call autotest_fnc_checkEqual;

        private _flat = [getPosATL player, 300, 50, 0, 0] call _fnc_find;
        ["flat fires: never on a road, and no other kind", _flat select { (_x select 1) isNotEqualTo 0 || { isOnRoad ASLToAGL (_x select 0) } }, []] call autotest_fnc_checkEqual;

        // next to a tree of the terrain, wherever the mission is
        private _trees = nearestTerrainObjects [player, ["TREE"], 5000, true, true];
        ["the terrain has a tree", _trees isNotEqualTo []] call autotest_fnc_check;
        if ( _trees isEqualTo [] ) exitWith {};
        private _found = [getPosATL (_trees select 0), 100, 0, 0, 1] call _fnc_find;
        ["fires in plants are found", _found isNotEqualTo []] call autotest_fnc_check;
        ["they are a tree or a bush", _found select { !((_x select 1) in [2, 3]) }, []] call autotest_fnc_checkEqual;
    }],

    ["Lights", {
        // [position ASL, kind] of large fires, metres east of the player
        private _fnc_receive = {
            private _list = _this apply { [AGLToASL (player modelToWorld [_x, 30, 0]), 1] };
            // in one go, like the event in the game. Otherwise the loop could run in the middle of it
            isNil { ["fires", _list] call storm_core_placement_fnc_receiveList };
        };

        [0, 10, 20, 200] call _fnc_receive;
        sleep 1;
        ["every fire is shown", call autotest_helper_fnc_firesShown, 4] call autotest_fnc_checkEqual;
        ["fires next to each other share a light", call autotest_helper_fnc_firesLights, 2] call autotest_fnc_checkEqual;

        [-300, -200, -100, 0, 100, 200, 300] call _fnc_receive;
        // the lights of the old ones fade for 6 seconds
        sleep 8;
        ["every fire of the new list is shown", call autotest_helper_fnc_firesShown, 7] call autotest_fnc_checkEqual;
        ["never more than 4 lights", call autotest_helper_fnc_firesLights, 4] call autotest_fnc_checkEqual;
        ["and no others in the game", count allMissionObjects "#lightpoint", 4] call autotest_fnc_checkEqual;

        [] call _fnc_receive;
        sleep 0.5;
        ["the flames go out at once", [call autotest_helper_fnc_firesShown, allMissionObjects "#particlesource"], [0, []]] call autotest_fnc_checkEqual;
        sleep 1.5;
        ["the lights fade, and the loop waits for them", [call autotest_helper_fnc_firesLights, "fires" in storm_core_placement_client], [4, true]] call autotest_fnc_checkEqual;
        call autotest_helper_fnc_checkNoFires;
    }],

    ["Through a storm", {
        // where they burn is random. This checks the chain and the cleanup
        storm_core_classCache set ["cfgstorms/autotest_fires", createHashMapFromArray [
            ["classname", "autotest_fires"], ["scope", 2], ["displayname", ""],
            ["fires", "storm_sfx_fires_Firestorm"]
        ]];
        ["autotest_fires", 0, 1] call storm_core_fnc_request;
        // one more every 2 seconds
        ["10 fires burn", [{ count call autotest_helper_fnc_firesActive isEqualTo 10 }, 60] call autotest_fnc_waitFor, count call autotest_helper_fnc_firesActive] call autotest_fnc_check;
        sleep 5;
        ["and no more than that", count call autotest_helper_fnc_firesActive, 10] call autotest_fnc_checkEqual;
        ["late joiners get the list", !isNil { cba_events_eventNamespaceJIP getVariable "storm_core_placement_list_fires" }] call autotest_fnc_check;
        ["none close to the player", (call autotest_helper_fnc_firesActive) select { (_x select 0) distance2D player < 49 }, []] call autotest_fnc_checkEqual;

        [0] call storm_core_fnc_stop;
        [10] call autotest_helper_fnc_checkClean;
        call autotest_helper_fnc_checkNoFires;
    }]
]
