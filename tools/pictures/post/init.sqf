// Pictures of the post-processing presets. tools\pictures.ps1 post runs it:
//   none                          the scene without a storm, at the start and at the end: they must look the same
//   <preset>_<intensity>          every preset
//   storm_<name>_<intensity>      the combinations of the old storms
//   view_<name>                   other cameras and night vision
// and a series in which the script measures the mean colour of the picture all the time, to find jumps.

call compile preprocessFileLineNumbers "common.sqf";
if !( hasInterface ) exitWith {};

postshots_fnc_storm = {
    params ["_storm", "_intensity"];
    [_storm, 0, _intensity] call storm_core_fnc_request;
    uiSleep 1;
};

postshots_fnc_end = {
    [0] call storm_core_fnc_stop;
    waitUntil { isNil "storm_core_state" };
};

[] spawn {
    call pictures_fnc_ready;

    // fixed light and weather, so pictures of different runs compare. forceWeatherChange is fine here, it is no storm
    setDate [2035, 6, 21, 10, 0];
    0 setFog 0;
    0 setOvercast 0.3;
    forceWeatherChange;
    setWind [0, 0, true];

    // --- scene: the runway with the hills behind it, and some strong colours
    ([] call pictures_fnc_runway) params ["_position", "_dir"];
    player setPosATL _position;
    player setDir _dir;
    {
        _x params ["_class", "_distance", "_angle"];
        private _vehicle = createVehicle [_class, _position getPos [_distance, _dir + _angle], [], 0, "CAN_COLLIDE"];
        _vehicle setDir (_dir + 60);
    } forEach [ ["C_Offroad_01_red_F", 14, -18], ["C_Offroad_01_blue_F", 14, 18], ["B_MRAP_01_F", 25, 0] ];
    private _fnc_sceneCamera = {
        private _behind = _position getPos [4, _dir + 180];
        _behind set [2, 0];
        _behind = AGLToASL _behind;
        _behind set [2, (_behind select 2) + 2];
        [_behind, _dir, 0] call pictures_fnc_camera;
    };
    call _fnc_sceneCamera;
    uiSleep 3;

    ["none_start"] call pictures_fnc_shot;

    // --- every preset
    {
        private _preset = _x;
        {
            ["shots_" + _preset, _x] call postshots_fnc_storm;
            [format ["%1_%2", _preset, _x * 100]] call pictures_fnc_shot;
        } forEach [0.5, 1];
        call postshots_fnc_end;
    } forEach ([[
        "CC_Alias", "CC_01", "CC_Mars_Storm", "CC_Muted_Green_Yellow",
        "CC_Muted_Pale_Blue", "CC_Frosted_Blue_Purple", "CC_ColdSnow", "CC_ColdSnow_Bleak",
        "FG_Basic", "FG_Storm", "FG_Storm_10", "FG_Storm_02",
        "DB_05", "DB_10", "DB_15", "DB_20", "DB_25", "DB_30"
    ]] call pictures_fnc_only);

    // only some presets: without the rest
    if ( pictures_run getOrDefault ["presets", []] isNotEqualTo [] ) exitWith {
        ["none_end"] call pictures_fnc_shot;
        call pictures_fnc_done;
    };

    // --- the old storms. 25 %: the colour corrections stay at their minimum, grain and blur are weaker
    {
        private _storm = _x;
        {
            [_storm, _x] call postshots_fnc_storm;
            [format ["%1_%2", _storm, _x * 100]] call pictures_fnc_shot;
        } forEach [0.25, 0.5, 1];
        call postshots_fnc_end;
    } forEach ["storm_Sandstorm", "storm_Sandstorm_Light", "storm_Duststorm_Green", "storm_SnowStorm", "storm_SnowStorm_Bleak"];

    // --- other views, all with the same storm
    ["storm_Sandstorm", 1] call postshots_fnc_storm;
    call pictures_fnc_endCamera;
    player switchCamera "INTERNAL";
    ["view_internal"] call pictures_fnc_shot;

    private _camera = "camera" camCreate (_position vectorAdd [0, 0, 4]);
    _camera camSetTarget (_position getPos [20, _dir]);
    _camera cameraEffect ["INTERNAL", "BACK"];
    _camera camCommit 0;
    uiSleep 1;
    ["view_camera"] call pictures_fnc_shot;
    _camera cameraEffect ["TERMINATE", "BACK"];
    camDestroy _camera;

    private _curator = createGroup sideLogic createUnit ["ModuleCurator_F", [0, 0, 0], [], 0, "NONE"];
    player assignCurator _curator;
    private _end = diag_tickTime + 5;
    waitUntil { !isNull getAssignedCuratorLogic player || { diag_tickTime > _end } };
    openCuratorInterface;
    uiSleep 3;
    ["view_zeus"] call pictures_fnc_shot;
    findDisplay 312 closeDisplay 2;
    uiSleep 1;
    ["view_after_zeus"] call pictures_fnc_shot;
    deleteVehicle _curator;

    ["Initialize", [player, [], true]] call BIS_fnc_EGSpectator;
    uiSleep 2;
    ["view_spectator"] call pictures_fnc_shot;
    ["Terminate"] call BIS_fnc_EGSpectator;
    uiSleep 1;

    // night vision, with and without a storm
    setDate [2035, 6, 21, 0, 0];
    player linkItem "NVGoggles";
    player action ["nvGoggles", player];
    uiSleep 3;
    ["view_nvg_storm"] call pictures_fnc_shot;
    call postshots_fnc_end;
    ["view_nvg_none"] call pictures_fnc_shot;
    player action ["nvGogglesOff", player];
    player unlinkItem "NVGoggles";
    setDate [2035, 6, 21, 10, 0];
    call _fnc_sceneCamera;
    uiSleep 3;

    // --- series: the mean colour must move in straight lines, with a bend at the marks but without a step
    ["series", "begin"] call pictures_fnc_log;
    uiSleep 2;
    {
        _x params ["_mark", "_code", "_wait"];
        ["mark", _mark] call pictures_fnc_log;
        call _code;
        uiSleep _wait;
    } forEach [
        ["sand 0 to 1 in 8 s, stopped after 4 s", { ["shots_CC_Mars_Storm", 8, 1] call storm_core_fnc_request }, 4],
        ["other preset in 6 s, stopped after 3 s", { ["shots_CC_Muted_Pale_Blue", 6, 1] call storm_core_fnc_request }, 3],
        ["end in 5 s", { [5] call storm_core_fnc_stop }, 8],
        ["weak storm, 0 to 0.2 in 5 s", { ["shots_CC_Mars_Storm", 5, 0.2] call storm_core_fnc_request }, 8],
        ["end in 5 s", { [5] call storm_core_fnc_stop }, 8],
        ["late joiner, half of 10 s is over: one step to the middle, then a line", {
            isNil {
                [createHashMapFromArray [
                    ["revision",  storm_core_revision + 1],
                    ["preset",    "shots_CC_Mars_Storm"],
                    ["timeStart", CBA_missionTime - 5],
                    ["timeEnd",   CBA_missionTime + 5],
                    ["slots",     createHashMapFromArray [ ["post_colorcorrections_0", ["post", "storm_fx_post_CC_Mars_Storm", 0, 1]] ]]
                ]] call storm_core_fnc_handleUpdate;
            };
        }, 8],
        ["end in 5 s", { [5] call storm_core_fnc_stop }, 8]
    ];
    ["series", "end"] call pictures_fnc_log;

    ["none_end"] call pictures_fnc_shot;

    call pictures_fnc_done;
};
