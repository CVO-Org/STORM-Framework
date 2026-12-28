// Pictures of the complete storms: <storm>-<view>-<time>-<intensity>
//   none-...                      the same views without a storm
//   view: foot (standing on the runway), across and along (the wind blows from left to right, or away from the camera), car (54 km/h), inside (the same from the driver's seat),
//         air (helicopter, 120 m above the ground)
//   time: day (10:00), dusk (shortly before sunset), night (full moon)
//
// The clouds are those from the mission start, because they need up to an hour to change. The script starts the game once
// for every intensity, with the clouds that the storm has then: see New-Round in tools\pictures.ps1.

call compile preprocessFileLineNumbers "common.sqf";
if !( hasInterface ) exitWith {};

// seconds until the air is full of particles. Dust lives for up to 40 seconds
#define FILL_DUST 32
#define FILL_SNOW 14
#define LIFE_DUST 40
#define FILL_MOVING 16

storms_fnc_setTime = {
    params ["_time"];
    setDate (storms_dates get _time);
    // eyes, lamps and the light of the sky
    uiSleep 3;
};

// all times of one view
storms_fnc_times = {
    params ["_storm", "_view", "_intensity"];
    private _percent = [str round (_intensity * 100), 3] call storms_fnc_pad;
    {
        [_x] call storms_fnc_setTime;
        [[_storm, _view, _x, _percent] joinString "-", ["snow " + str (rainParams param [15, false])]] call pictures_fnc_shot;
    } forEach (pictures_run get "times");
};

storms_fnc_pad = {
    params ["_text", "_width"];
    while { count _text < _width } do { _text = "0" + _text };
    _text
};

storms_fnc_toSpot = {
    player setPosATL (storms_spot getPos [4, storms_dir] getPos [1.2, storms_dir + 90]);
    player setDir storms_dir;
    player setVelocity [0, 0, 0];
    private _position = AGLToASL storms_spot;
    _position set [2, (_position select 2) + 1.8];
    [_position, storms_dir, 1] call pictures_fnc_camera;
};

// [storm, intensity, view, class, speed in m/s, height in m, metres before the spot, camera: behind, above, pitch. [] for the eyes of the driver]
storms_fnc_drive = {
    params ["_storm", "_intensity", "_view", "_class", "_speed", "_height", "_before", "_camera"];
    ["step", _storm, _view] call pictures_fnc_log;

    private _from = storms_spot getPos [_before, storms_dir + 180];
    private _vehicle = createVehicle [_class, [0, 0, 1000], [], 0, ["NONE", "FLY"] select ( _height > 0 )];
    _vehicle allowDamage false;
    _vehicle setDir storms_dir;
    _vehicle setPosATL [_from select 0, _from select 1, 0.2 + _height];
    player moveInDriver _vehicle;
    _vehicle engineOn true;
    _vehicle setPilotLight true;
    if ( _camera isEqualTo [] ) then {
        call pictures_fnc_endCamera;
        _vehicle switchCamera "INTERNAL";
    };

    private _handle = [{
        (_this select 0) params ["_vehicle", "_speed", "_height", "_start", "_startTime", "_camera"];
        private _velocity = [_speed * sin storms_dir, _speed * cos storms_dir, 0];
        if ( _height > 0 ) then {
            // calculated from the start: a position read from the aircraft and set again holds it in place
            private _position = _start vectorAdd (_velocity vectorMultiply (time - _startTime));
            _position set [2, (_position select 2) max ((getTerrainHeightASL _position) + _height / 2)];
            _vehicle setPosASL _position;
            _vehicle setVectorDirAndUp [vectorNormalized _velocity, [0, 0, 1]];
        } else {
            _velocity set [2, velocity _vehicle select 2];
        };
        _vehicle setVelocity _velocity;
        if ( _camera isNotEqualTo [] ) then { ([_vehicle] + _camera) call pictures_fnc_followCamera };
    }, 0, [_vehicle, _speed, _height, getPosASL _vehicle, time, _camera]] call CBA_fnc_addPerFrameHandler;

    uiSleep ([FILL_MOVING, 2] select (_storm isEqualTo "none"));
    [_storm, _view, _intensity] call storms_fnc_times;
    ["check", _view, "travelled " + str round (_vehicle distance2D _from), "height " + str round (getPosATL _vehicle select 2)] call pictures_fnc_log;

    [_handle] call CBA_fnc_removePerFrameHandler;
    moveOut player;
    deleteVehicle _vehicle;
    call storms_fnc_toSpot;
};

// every view of one storm, which is running already
storms_fnc_views = {
    params ["_storm", "_intensity"];
    private _views = pictures_run get "views";
    if ( "foot" in _views ) then { [_storm, "foot", _intensity] call storms_fnc_times };
    // the wind blows from left to right, and away from the camera. Bands and streaks look different from both sides
    {
        _x params ["_view", "_turn"];
        if !( _view in _views ) then { continue };
        private _position = (AGLToASL storms_spot) vectorAdd [0, 0, 1.7];
        [_position, storms_dir + _turn, -3] call pictures_fnc_camera;
        [_storm, _view, _intensity] call storms_fnc_times;
        call storms_fnc_toSpot;
    } forEach [["across", 0], ["along", 90]];
    if ( "car" in _views ) then { [_storm, _intensity, "car", "C_Offroad_01_F", 15, 0, 300, [9, 3.2, -6]] call storms_fnc_drive };
    if ( "inside" in _views ) then { [_storm, _intensity, "inside", "C_Offroad_01_F", 15, 0, 300, []] call storms_fnc_drive };
    if ( "air" in _views ) then { [_storm, _intensity, "air", "C_Heli_Light_01_civil_F", 40, 120, 800, [16, 5, -10]] call storms_fnc_drive };
};

storms_fnc_isDusty = {
    params ["_preset"];
    private _particles = ((["CfgStorm_Presets", _preset] call storm_core_fnc_getPreset) getOrDefault ["particle", createHashMap]) getOrDefault ["presets", []];
    _particles findIf { !("_snow" in toLowerANSI _x) || { "snowburst" in toLowerANSI _x } } isNotEqualTo -1
};

// Does the script get a picture while the monitor is off? Only with -MonitorTest
storms_fnc_monitorTest = {
    ["storm_presets_Sandstorm", 0, 1] call storm_core_fnc_request;
    uiSleep FILL_DUST;
    { [_x] call pictures_fnc_shot } forEach ["monitor-on-1", "monitor-on-2"];
    ["display", "off"] call pictures_fnc_log;
    uiSleep 10;
    for "_i" from 1 to 8 do {
        [format ["monitor-off-%1", _i]] call pictures_fnc_shot;
        uiSleep 5;
    };
    ["display", "on"] call pictures_fnc_log;
    uiSleep 10;
    { [_x] call pictures_fnc_shot } forEach ["monitor-back-1", "monitor-back-2"];
};

[] spawn {
    call pictures_fnc_ready;
    // no lids in front of the camera: a dense storm irritates the eyes, and they squint
    storm_sfx_blink_set_strength = 0;

    storms_dates = call pictures_fnc_dates;
    ["check", "clouds at the start", "overcast " + str overcast, "dusk " + str (storms_dates get "dusk")] call pictures_fnc_log;

    // --- scene: something to look at in 12, 40, 100 and 200 m, to see how far one can see. Lamps for the night
    0 setFog 0;
    0 setRain 0;
    setWind [3, 3, true];
    ([] call pictures_fnc_runway) params ["_spot", "_dir"];
    storms_spot = _spot;
    storms_dir = _dir;
    storms_static = (pictures_run get "views") arrayIntersect ["foot", "across", "along"];
    // a storm keeps the direction of the wind
    if ( "across" in storms_static || { "along" in storms_static } ) then { setWind [4 * sin (_dir + 90), 4 * cos (_dir + 90), true] };
    {
        _x params ["_distance", "_class"];
        private _vehicle = createVehicle [_class, _spot getPos [_distance, _dir] getPos [7, _dir + 90], [], 0, "CAN_COLLIDE"];
        _vehicle setDir (_dir + 60);
        private _lamp = createVehicle ["Land_LampStreet_F", _spot getPos [_distance + 8, _dir] getPos [9, _dir - 90], [], 0, "CAN_COLLIDE"];
        _lamp setDir (_dir + 90);
    } forEach [ [12, "C_Offroad_01_red_F"], [40, "C_Offroad_01_blue_F"], [100, "B_MRAP_01_F"], [200, "B_Truck_01_covered_F"] ];
    call storms_fnc_toSpot;
    uiSleep 3;

    if ( pictures_run getOrDefault ["monitorTest", false] ) exitWith {
        setDate (storms_dates get "day");
        call storms_fnc_monitorTest;
        call pictures_fnc_done;
    };

    // --- without a storm
    ["none", 0] call storms_fnc_views;

    // --- the storms. Their time of day is the one of the last picture until the next one is set
    private _dustUntil = 0;
    {
        private _storm = _x;
        private _preset = "storm_presets_" + _storm;
        private _dusty = [_preset] call storms_fnc_isDusty;
        {
            private _intensity = _x;
            ["step", _storm, str _intensity] call pictures_fnc_log;
            if !( [_preset, 0, _intensity] call storm_core_fnc_handleRequest ) then { ["ERROR", "request failed", _preset] call pictures_fnc_log };

            // until the new particles are there and the dust of the last storm is gone
            private _ready = time + ([FILL_SNOW, FILL_DUST] select _dusty);
            if ( storms_static isNotEqualTo [] ) then { waitUntil { uiSleep 0.5; time > (_ready max _dustUntil) } };
            [_storm, _intensity] call storms_fnc_views;
            if ( _dusty ) then { _dustUntil = time + LIFE_DUST };

            [0] call storm_core_fnc_stop;
            private _end = diag_tickTime + 10;
            waitUntil { isNil "storm_core_state" || { diag_tickTime > _end } };
            if ( !isNil "storm_core_state" ) then { ["ERROR", "the storm didn't end", _storm] call pictures_fnc_log };
        } forEach (pictures_run get "intensities");
    } forEach (pictures_run get "storms");

    call pictures_fnc_done;
};
