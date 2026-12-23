// Pictures of effects that last less than a second. tools\pictures.ps1 moments runs it, -Preset lightning or blink for one of them.
// The script takes a fast series of every moment and saves it as one sheet, and these as single pictures:
//   lightning-<place or storm>-<distance>-<time>-<bolt model>_<ms>    ms after the start of the strike
//   blink-<storm>-<what>_<ms>                                         ms after the start of the blink
// Both run in real time, so slow motion doesn't help.

call compile preprocessFileLineNumbers "common.sqf";
if !( hasInterface ) exitWith {};

#define FILL 32

// [name, milliseconds of the single pictures, code that starts the moment, its arguments]
moments_fnc_burst = {
    params ["_name", "_keep", "_fnc_start", ["_arguments", []]];
    // the script needs a moment to see the line
    ["burst", _name, "2.6"] call pictures_fnc_log;
    uiSleep 1;
    _arguments call _fnc_start;
    systemTimeUTC params ["", "", "", "_hour", "_minute", "_second", "_ms"];
    ["keep", _name, (((_hour * 60 + _minute) * 60 + _second) * 1000 + _ms) toFixed 0, _keep joinString ","] call pictures_fnc_log;
    // the series goes on for a moment, then the script saves the pictures
    uiSleep 9;
};

moments_fnc_setTime = {
    params ["_time"];
    setDate (moments_dates get _time);
    uiSleep 3;
};

// The event for all clients, because the function for a strike chooses the model by chance. [name, position ASL, model 1 or 2]
moments_fnc_strike = {
    params ["_name", "_position", "_model"];
    [format ["lightning-%1-%2", _name, _model], [50, 300, 500], {
        ["storm_sfx_lightning_show", _this] call CBA_fnc_localEvent;
    }, [_position, format ["Lightning%1_F", _model], 0, ["storm_sfx_lightning_ThunderNear01", "storm_sfx_lightning_ThunderMiddle01", "storm_sfx_lightning_ThunderFar01"], 1]] call moments_fnc_burst;
};

// the point on the ground ahead of the camera
moments_fnc_ahead = {
    params ["_distance"];
    [moments_spot getPos [_distance, moments_dir], 0] call storm_sfx_lightning_fnc_getStrikePoint
};

moments_fnc_toSpot = {
    private _position = AGLToASL moments_spot;
    _position set [2, (_position select 2) + 1.8];
    [_position, moments_dir, 8] call pictures_fnc_camera;
    uiSleep 2;
};

// looks at an object from a distance, and lets lightning strike it
moments_fnc_strikeObject = {
    params ["_name", "_object"];
    private _strike = [getPosASL _object, 10] call storm_sfx_lightning_fnc_getStrikePoint;
    private _height = (_strike select 2) - (getTerrainHeightASL _strike);
    private _distance = 25 + _height * 1.5;
    private _camera = (ASLToAGL _strike) getPos [_distance, (_object getDir moments_spot)];
    _camera = AGLToASL [_camera select 0, _camera select 1, 2];
    private _pitch = ((_strike select 2) - (_camera select 2)) atan2 _distance;
    [_camera, _camera getDir _strike, _pitch] call pictures_fnc_camera;
    ["check", _name, typeOf _object, "strike " + str _strike, "above the ground " + (_height toFixed 1)] call pictures_fnc_log;
    uiSleep 3;
    [_name + "-day", _strike, 1] call moments_fnc_strike;
};

moments_fnc_lightning = {
    call moments_fnc_toSpot;
    {
        _x params ["_distance", "_time", "_models"];
        [_time] call moments_fnc_setTime;
        private _position = [_distance] call moments_fnc_ahead;
        { [format ["ground-%1m-%2", _distance, _time], _position, _x] call moments_fnc_strike } forEach _models;
    } forEach [
        [50, "day", [1, 2]], [300, "day", [1, 2]], [600, "day", [1, 2]],
        [50, "dusk", [1]], [300, "dusk", [1]],
        [50, "night", [1]], [300, "night", [1]], [600, "night", [1]]
    ];

    // --- tall objects: is the lower end at the top?
    ["day"] call moments_fnc_setTime;
    {
        _x params ["_name", "_class", "_side"];
        private _object = createVehicle [_class, moments_spot getPos [180, moments_dir] getPos [_side, moments_dir + 90], [], 0, "CAN_COLLIDE"];
        if ( isNull _object ) then { ["ERROR", "no object", _class] call pictures_fnc_log; continue };
        uiSleep 1;
        [_name, _object] call moments_fnc_strikeObject;
        deleteVehicle _object;
    } forEach [["mast", "Land_TTowerSmall_1_F", 0], ["house", "Land_i_House_Small_01_V1_F", 0]];

    private _trees = nearestTerrainObjects [moments_spot, ["TREE"], 1500, true, true] select { (0 boundingBoxReal _x) select 1 select 2 > 4 };
    if ( _trees isEqualTo [] ) then {
        ["check", "no tree near the runway"] call pictures_fnc_log;
    } else {
        ["tree", _trees select 0] call moments_fnc_strikeObject;
    };

    // --- in the storms
    {
        private _storm = _x;
        call moments_fnc_toSpot;
        ["storm_presets_" + _storm, 0, 1] call storm_core_fnc_request;
        uiSleep FILL;
        {
            _x params ["_distance", "_time"];
            [_time] call moments_fnc_setTime;
            [format ["%1-%2m-%3", _storm, _distance, _time], [_distance] call moments_fnc_ahead, 1] call moments_fnc_strike;
        } forEach [[50, "day"], [300, "day"], [300, "night"]];
        call moments_fnc_stop;
    } forEach ["Sandstorm", "SnowStorm"];
};

moments_fnc_stop = {
    [0] call storm_core_fnc_stop;
    private _end = diag_tickTime + 10;
    waitUntil { isNil "storm_core_state" || { diag_tickTime > _end } };
    if ( !isNil "storm_core_state" ) then { ["ERROR", "the storm didn't end"] call pictures_fnc_log };
};

// [name, seconds, darkness, blur]
moments_fnc_blink = {
    params ["_name", "_duration", "_darkness", "_blur"];
    // from 30 to 45 % of the time it is darkest
    private _keep = [0.15, 0.375, 0.7] apply { round (_x * _duration * 1000) };
    ["check", _name, "can blink " + str ([] call storm_sfx_blink_fnc_canBlink), "vision mode " + str currentVisionMode player] call pictures_fnc_log;
    ["blink-" + _name, _keep, {
        params ["_duration", "_darkness", "_blur"];
        [_duration, 1, 0, 0, _darkness, _blur] call storm_sfx_blink_fnc_startBlink;
    }, [_duration, _darkness, _blur]] call moments_fnc_burst;
};

moments_fnc_blinking = {
    // a blink needs the eyes of the player, no other camera
    call pictures_fnc_endCamera;
    player setPosATL moments_spot;
    player setDir moments_dir;
    removeGoggles player;
    removeHeadgear player;
    player switchCamera "INTERNAL";
    {
        _x params ["_storm", "_darkness", "_blur"];
        ["day"] call moments_fnc_setTime;
        ["moments_" + _storm, 0, 1] call storm_core_fnc_request;
        uiSleep FILL;
        [_storm + "-slow", 1, _darkness, _blur] call moments_fnc_blink;
        [_storm + "-real", [0.35, 0.3] select (_storm == "SnowStorm"), _darkness, _blur] call moments_fnc_blink;
        if ( _storm == "Sandstorm" ) then {
            player addGoggles "G_Spectacles";
            uiSleep 2;
            [_storm + "-spectacles", 1, _darkness, _blur] call moments_fnc_blink;
            removeGoggles player;
        };

        ["night"] call moments_fnc_setTime;
        player linkItem "NVGoggles";
        player action ["nvGoggles", player];
        uiSleep 3;
        [_storm + "-nightvision", 1, _darkness, _blur] call moments_fnc_blink;
        player unlinkItem "NVGoggles";
        call moments_fnc_stop;
    } forEach [["Sandstorm", 0.95, 2], ["SnowStorm", 0.7, 1]];
};

[] spawn {
    call pictures_fnc_ready;
    moments_dates = call pictures_fnc_dates;
    0 setFog 0;
    0 setRain 0;
    ([] call pictures_fnc_runway) params ["_spot", "_dir"];
    moments_spot = _spot;
    moments_dir = _dir;
    {
        _x params ["_distance", "_class"];
        private _vehicle = createVehicle [_class, _spot getPos [_distance, _dir] getPos [7, _dir + 90], [], 0, "CAN_COLLIDE"];
        _vehicle setDir (_dir + 60);
        _vehicle allowDamage false;
    } forEach [ [12, "C_Offroad_01_red_F"], [40, "C_Offroad_01_blue_F"], [100, "B_MRAP_01_F"] ];
    // behind the camera
    player setPosATL (_spot getPos [5, _dir + 180]);

    { call (_x select 1) } forEach ([[
        ["lightning", moments_fnc_lightning],
        ["blink", moments_fnc_blinking]
    ], { _x select 0 }] call pictures_fnc_only);

    call pictures_fnc_done;
};
