/*
* Author: Zorn
* The effect "fires": presets, the places the server picks, how many burn, the lights on the client and the cleanup.
* What the fires look like is nothing a test can tell.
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
    { !isNull (_x select 0) } count values (missionNamespace getVariable ["storm_sfx_fires_shown", createHashMap])
};

autotest_helper_fnc_checkNoFires = {
    ["no loop on the server", [{ isNil "storm_sfx_fires_loopHandle" }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
    // the light fades for 6 seconds
    ["no loop on the client", [{ isNil "storm_sfx_fires_clientHandle" }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
    ["no JIP event left", isNil { cba_events_eventNamespaceJIP getVariable "storm_sfx_fires_fires" }] call autotest_fnc_check;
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
            private _fire = [getPosASL player, _kind] call storm_sfx_fires_fnc_createFire;
            if ( (_fire select 1) isEqualTo [] || { objNull in (_fire select 1) } ) then { _wrong pushBack _kind };
            deleteVehicle (_fire select 1);
        };
        ["every kind of fire has its sources", _wrong, []] call autotest_fnc_checkEqual;
        private _cloudlets = ["Flames", "Flames_Low", "Flames_Tree", "Flames_Bush", "Glow", "Glow_Small", "Smoke", "Sparks", "Embers"] apply { "storm_sfx_fires_" + _x };
        ["every cloudlet exists", _cloudlets select { getNumber (configFile >> "CfgCloudlets" >> _x >> "interval") <= 0 }, []] call autotest_fnc_checkEqual;
    }],

    ["Places", {
        private _wrong = [];
        for "_i" from 1 to 30 do {
            private _place = [player, [player], 50, 300, 1] call storm_sfx_fires_fnc_findPosition;
            if ( _place isEqualTo [] ) then { continue };
            _place params ["_position", "_kind"];
            private _distance = player distance2D _position;
            if ( _distance < 49 || { _distance > 301 } || { _kind isNotEqualTo 1 } || { surfaceIsWater _position } || { abs ((_position select 2) - getTerrainHeightASL _position) > 0.1 } ) then { _wrong pushBack _place };
        };
        ["large fires: on the ground, between the two distances", _wrong, []] call autotest_fnc_checkEqual;

        _wrong = [];
        for "_i" from 1 to 30 do {
            private _place = [player, [player], 50, 300, 0] call storm_sfx_fires_fnc_findPosition;
            if ( _place isNotEqualTo [] && { isOnRoad ASLToAGL (_place select 0) } ) then { _wrong pushBack _place };
        };
        ["flat fires: never on a road", _wrong, []] call autotest_fnc_checkEqual;

        // next to a tree of the terrain, wherever the mission is
        private _trees = nearestTerrainObjects [player, ["TREE"], 5000, true, true];
        ["the terrain has a tree", _trees isNotEqualTo []] call autotest_fnc_check;
        if ( _trees isEqualTo [] ) exitWith {};
        private _center = createVehicle ["Land_HelipadEmpty_F", getPosATL (_trees select 0), [], 0, "CAN_COLLIDE"];
        private _found = [];
        for "_i" from 1 to 10 do { _found pushBack ([_center, [], 0, 100, 2] call storm_sfx_fires_fnc_findPosition) };
        deleteVehicle _center;
        _found = _found - [[]];
        ["fires in plants are found", _found isNotEqualTo []] call autotest_fnc_check;
        ["they are a tree or a bush", _found select { !((_x select 1) in [2, 3]) }, []] call autotest_fnc_checkEqual;
    }],

    ["Lights", {
        // [position ASL, kind] of large fires, metres east of the player
        private _fnc_list = { _this apply { [AGLToASL (player modelToWorld [_x, 30, 0]), 1] } };

        [[0, 10, 20, 200] call _fnc_list] call storm_sfx_fires_fnc_receiveFires;
        sleep 1;
        ["every fire is shown", count storm_sfx_fires_shown, 4] call autotest_fnc_checkEqual;
        ["fires next to each other share a light", call autotest_helper_fnc_firesLights, 2] call autotest_fnc_checkEqual;

        [[-300, -200, -100, 0, 100, 200, 300] call _fnc_list] call storm_sfx_fires_fnc_receiveFires;
        // the lights of the old ones fade for 6 seconds
        sleep 8;
        ["every fire of the new list is shown", count storm_sfx_fires_shown, 7] call autotest_fnc_checkEqual;
        ["never more than 4 lights", call autotest_helper_fnc_firesLights, 4] call autotest_fnc_checkEqual;
        ["and no others in the game", count allMissionObjects "#lightpoint", 4] call autotest_fnc_checkEqual;

        [[]] call storm_sfx_fires_fnc_receiveFires;
        call autotest_helper_fnc_checkNoFires;
    }],

    ["Through a storm", {
        // where they burn is random. This checks the chain and the cleanup
        storm_core_classCache set ["cfgstorm_presets/autotest_fires", createHashMapFromArray [
            ["classname", "autotest_fires"], ["scope", 2], ["displayname", ""],
            ["fires", createHashMapFromArray [ ["presets", ["storm_sfx_fires_Firestorm"]], ["coef", 1] ]]
        ]];
        ["autotest_fires", 0, 1] call storm_core_fnc_request;
        // one more every 2 seconds
        ["10 fires burn", [{ count (missionNamespace getVariable ["storm_sfx_fires_active", []]) isEqualTo 10 }, 60] call autotest_fnc_waitFor, count (missionNamespace getVariable ["storm_sfx_fires_active", []])] call autotest_fnc_check;
        sleep 5;
        ["and no more than that", count storm_sfx_fires_active, 10] call autotest_fnc_checkEqual;
        ["late joiners get the list", !isNil { cba_events_eventNamespaceJIP getVariable "storm_sfx_fires_fires" }] call autotest_fnc_check;
        ["none close to the player", storm_sfx_fires_active select { (_x select 0) distance2D player < 49 }, []] call autotest_fnc_checkEqual;

        [0] call storm_core_fnc_stop;
        [10] call autotest_helper_fnc_checkClean;
        call autotest_helper_fnc_checkNoFires;
    }]
]
