// Shared by all picture missions, the first line of every init.sqf. tools\pictures.ps1 copies this file next to it, and writes run.sqf.
//
// The RPT gets "[storm][pictures] ..." lines for the script:
//   shot|<name>|<values>, next|<name>     the script takes the picture from the game window between the two
//   display|off, display|on               the script switches the monitor, only with -MonitorTest
//   burst|<name>|<seconds>                the script takes a fast series for that long
//   keep|<name>|<start>|<ms>,<ms>         which moments of it become single pictures. Start: ms since midnight UTC
//   result|...                            a row for ai.csv
//   series|begin, series|end, mark|<text> the script measures the mean colour in between
//   check|..., step|...                   values and progress. Without any line for 3 minutes the script closes the game
//   ERROR|...                             the run counts as failed
//   done|true                             everything was set up

// seconds that a picture stands still for the script
#define HOLD 2
// the backslash written as a character code, so no tool reads it as an escape
#define FOLDER ("storm_pictures" + toString [92])

// what the script was asked for: [[key, value], ...]
pictures_run = createHashMapFromArray (call compile preprocessFile "run.sqf");

pictures_fnc_log = { diag_log text ("[storm][pictures] " + (_this joinString "|")); };

// [name, more values for the log <ARRAY of STRING>]
pictures_fnc_shot = {
    params ["_name", ["_values", []]];
    // the motion blur settles
    uiSleep 0.6;
    private _fps = round diag_fps;

    // A second picture by the game, without colour corrections and film grain, in case the script only gets a black window.
    // Needs HDR quality >= 16. The file is written a few frames later
    screenshot (FOLDER + _name + ".png");
    private _frame = diag_frameNo;
    waitUntil { diag_frameNo > _frame + 2 };

    ([
        "shot", _name,
        "overcast " + (overcast toFixed 2), "rain " + (rain toFixed 2), "fog " + (fog toFixed 2),
        "wind " + (vectorMagnitude wind toFixed 1), "fps " + str _fps
    ] + _values) call pictures_fnc_log;
    uiSleep HOLD;
    ["next", _name] call pictures_fnc_log;
};

// Moves the camera at once. It doesn't belong to a unit, so the mouse can't turn it.
// [position ASL, direction in degrees, pitch in degrees]
pictures_fnc_camera = {
    params ["_position", "_direction", ["_pitch", 0]];
    if ( isNil "pictures_cam" || { isNull pictures_cam } ) then {
        pictures_cam = "camera" camCreate [0, 0, 100];
        pictures_cam cameraEffect ["internal", "back"];
        pictures_cam camSetFov 0.75;
        pictures_cam camCommit 0;
        showCinemaBorder false;
        cameraEffectEnableHUD false;
    };
    pictures_cam setPosASL _position;
    pictures_cam setVectorDirAndUp [
        [sin _direction * cos _pitch, cos _direction * cos _pitch, sin _pitch],
        [-(sin _direction) * sin _pitch, -(cos _direction) * sin _pitch, cos _pitch]
    ];
};

pictures_fnc_endCamera = {
    if ( isNil "pictures_cam" ) exitWith {};
    pictures_cam cameraEffect ["terminate", "back"];
    camDestroy pictures_cam;
    pictures_cam = nil;
};

// Places the camera behind a vehicle every frame, always level. [vehicle, metres behind, metres above, pitch]
pictures_fnc_followCamera = {
    params ["_vehicle", "_behind", "_above", "_pitch"];
    private _position = (getPosASLVisual _vehicle) getPos [_behind, getDirVisual _vehicle + 180];
    _position set [2, (getPosASLVisual _vehicle select 2) + _above];
    [_position, getDirVisual _vehicle, _pitch] call pictures_fnc_camera;
};

// [position AGL, direction] of the main runway: flat, open, and with the hills behind it
pictures_fnc_runway = {
    params [["_distance", 450]];
    private _world = configFile >> "CfgWorlds" >> worldName;
    private _ils = getArray (_world >> "ilsDirection");
    private _start = getArray (_world >> "ilsPosition");
    if ( count _ils < 3 || { count _start < 2 } || { surfaceIsWater _start } ) exitWith {
        ["ERROR", "no runway on " + worldName] call pictures_fnc_log;
        [[worldSize / 2, worldSize / 2, 0], 0]
    };
    private _direction = ((_ils select 0) atan2 (_ils select 2)) + 180;
    private _position = _start getPos [_distance, _direction];
    ["check", "runway", str _position, "direction " + str _direction] call pictures_fnc_log;
    [_position, _direction]
};

// The same day for all pictures, with the fullest moon of June: HashMap with "morning" (half an hour after sunrise), "day" (10:00),
// "dusk" (half an hour before sunset) and "night" (midnight)
pictures_fnc_dates = {
    private _moons = [];
    for "_day" from 1 to 28 do { _moons pushBack [moonPhase [2035, 6, _day, 0, 0], _day] };
    _moons sort false;
    private _day = (_moons select 0) select 1;
    ([2035, 6, _day, 12, 0] call BIS_fnc_sunriseSunsetTime) params ["_sunrise", "_sunset"];
    _sunrise = _sunrise + 0.5;
    _sunset = _sunset - 0.5;
    createHashMapFromArray [
        ["morning", [2035, 6, _day, floor _sunrise, floor ((_sunrise mod 1) * 60)]],
        ["day",   [2035, 6, _day, 10, 0]],
        ["dusk",  [2035, 6, _day, floor _sunset, floor ((_sunset mod 1) * 60)]],
        ["night", [2035, 6, _day, 0, 0]]
    ]
};

// Shows yellow lines of text on black at the bottom right, also over a black screen, so someone who watches a video run knows what it shows. [] removes it.
// Not for pictures. [lines]
pictures_fnc_label = {
    params ["_lines"];
    disableSerialization;
    private _display = findDisplay 46;
    private _label = _display displayCtrl 7946;
    if ( isNull _label ) then {
        _label = _display ctrlCreate ["RscStructuredText", 7946];
        _label ctrlSetBackgroundColor [0, 0, 0, 1];
        _label ctrlSetTextColor [1, 0.85, 0, 1];
    };
    _label ctrlSetStructuredText parseText format ["<t size='1.6'>%1</t>", _lines joinString "<br/>"];
    private _height = 0.07 * count _lines;
    _label ctrlSetPosition [safeZoneX + safeZoneW - 0.83, safeZoneY + safeZoneH - 0.03 - _height, 0.8, _height];
    _label ctrlCommit 0;
};

// Keeps only what the script was asked for. An empty list in the run means everything. [list, code that returns the name]
pictures_fnc_only = {
    params ["_list", ["_fnc_name", { _x }]];
    private _only = (pictures_run getOrDefault ["presets", []]) apply { toLowerANSI _x };
    if ( _only isEqualTo [] ) exitWith { _list };
    _list select { (toLowerANSI (call _fnc_name)) in _only }
};

pictures_fnc_ready = {
    // keyboard and mouse off: nobody is at the PC, and a touched mouse must not change a picture
    disableUserInput true;
    waitUntil { missionNamespace getVariable ["cba_settings_ready", false] };
    waitUntil { !isNull player && { time > 1 } };
    uiSleep 1;
    player allowDamage false;
    showHUD false;
    enableEnvironment false;
    ace_weather_windSimulation = false;
    // saving a picture makes the frame rate drop
    storm_core_particle_set_adaptive = false;
    ["step", "ready", worldName] call pictures_fnc_log;
};

pictures_fnc_done = {
    [] call pictures_fnc_endCamera;
    disableUserInput false;
    ["done", "true"] call pictures_fnc_log;
    // flag for init3DEN.sqf: the editor quits the game once the preview has ended
    uiNamespace setVariable ["pictures_done", true];
    endMission "END1";
    uiSleep 10;
    forceEnd;
};
