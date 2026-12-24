/*
* Author: Zorn
* storm_core_fnc_getFollowObject for views other than the player's own unit: Zeus, remote control and spectators.
* The unit and its vehicle are tested in the storm suite.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["follow"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

[
    ["Zeus camera", {
        private _curator = createGroup sideLogic createUnit ["ModuleCurator_F", [0, 0, 0], [], 0, "NONE"];
        player assignCurator _curator;
        [{ !isNull getAssignedCuratorLogic player }, 5] call autotest_fnc_waitFor;
        openCuratorInterface;

        if !( [{ !isNull curatorCamera }, 5] call autotest_fnc_waitFor ) exitWith {
            ["the Zeus interface didn't open"] call autotest_fnc_skip;
            deleteVehicle _curator;
        };
        curatorCamera setPosASL AGLToASL (autotest_base vectorAdd [200, 200, 50]);
        uiSleep 0.5;
        ["the camera", [] call storm_core_fnc_getFollowObject, curatorCamera] call autotest_fnc_checkEqual;
        [format ["velocity of the camera at rest: %1", velocity curatorCamera]] call autotest_fnc_log;

        findDisplay 312 closeDisplay 2;
        ["back to the unit", [{ ([] call storm_core_fnc_getFollowObject) isEqualTo player }, 5] call autotest_fnc_waitFor, cameraOn] call autotest_fnc_check;
        deleteVehicle _curator;
    }],

    ["Remote control", {
        private _unit = createGroup civilian createUnit ["C_man_1", autotest_base vectorAdd [50, 50, 0], [], 0, "NONE"];
        player remoteControl _unit;
        _unit switchCamera "INTERNAL";
        uiSleep 0.5;
        ["the controlled unit", [] call storm_core_fnc_getFollowObject, _unit] call autotest_fnc_checkEqual;

        private _vehicle = createVehicle ["B_Quadbike_01_F", autotest_base vectorAdd [60, 50, 0], [], 0, "NONE"];
        _unit moveInDriver _vehicle;
        uiSleep 0.5;
        ["its vehicle", [] call storm_core_fnc_getFollowObject, _vehicle] call autotest_fnc_checkEqual;

        objNull remoteControl _unit;
        player switchCamera "INTERNAL";
        uiSleep 0.5;
        ["back to the unit", [] call storm_core_fnc_getFollowObject, player] call autotest_fnc_checkEqual;
        deleteVehicleCrew _vehicle;
        deleteVehicle _vehicle;
    }],

    ["Spectator of the base game", {
        ["Initialize", [player, [], true]] call BIS_fnc_EGSpectator;
        private _camera = missionNamespace getVariable ["BIS_EGSpectatorCamera_camera", objNull];
        uiSleep 1;
        ["free camera", !isNull _camera && { ([] call storm_core_fnc_getFollowObject) isEqualTo _camera }, [_camera, missionNamespace getVariable "BIS_EGSpectatorCamera_cameraMode"]] call autotest_fnc_check;

        ["Terminate"] call BIS_fnc_EGSpectator;
        ["back to the unit", [{ ([] call storm_core_fnc_getFollowObject) isEqualTo player }, 5] call autotest_fnc_waitFor, cameraOn] call autotest_fnc_check;
    }],

    ["Spectator of ACE", {
        if ( isNil "ace_spectator_fnc_setSpectator" ) exitWith { ["ACE spectator not loaded"] call autotest_fnc_skip };

        private _unit = createGroup civilian createUnit ["C_man_1", autotest_base vectorAdd [50, 50, 0], [], 0, "NONE"];
        [true, true, false] call ace_spectator_fnc_setSpectator;
        uiSleep 1;

        [0, _unit] call ace_spectator_fnc_setCameraAttributes;
        uiSleep 0.5;
        private _camera = missionNamespace getVariable ["ace_spectator_camera", objNull];
        ["free camera", !isNull _camera && { ([] call storm_core_fnc_getFollowObject) isEqualTo _camera }, _camera] call autotest_fnc_check;

        {
            [_x, _unit] call ace_spectator_fnc_setCameraAttributes;
            uiSleep 0.5;
            [format ["mode %1: the watched unit", _x], [] call storm_core_fnc_getFollowObject, _unit] call autotest_fnc_checkEqual;
        } forEach [1, 2];

        [false] call ace_spectator_fnc_setSpectator;
        ["back to the unit", [{ ([] call storm_core_fnc_getFollowObject) isEqualTo player }, 5] call autotest_fnc_waitFor, cameraOn] call autotest_fnc_check;
        deleteVehicle _unit;
    }]
]
