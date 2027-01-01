// How far can one see in a fog? tools\pictures.ps1 visibility runs it.
// Black and grey plates stand at known distances: every metre up to 50 m, every 10 m up to 200 m, every 50 m up to 500 m, then up to
// 2 km. The fog between them and the camera takes away their contrast. The script reads it from every picture, writes it to
// visibility.csv, and compares terrains. All plates look equally large, side by side, the furthest ones in the middle.
//
// The camera is at the height of the eyes over the runway. Three kinds of pictures: the fog presets, the engine itself, and whole storms
// with their particles and colours.
//
// With -Places the camera is 30 m above the ground, also at a low, a middle and a high place, not only over the runway: runway_..., low_..., middle_... and high_...
//
// RPT: plate|<distance>|<black or grey>|<x>|<y>    where a plate is in the picture, 0 to 1

call compile preprocessFileLineNumbers "common.sqf";
if !( hasInterface ) exitWith {};

#define HEIGHT_PLACES 30
#define HEIGHT_EYES 1.7
// degrees: how large every plate looks, and from one distance to the next
#define PLATE_ANGLE 0.55
#define PLATE_STEP 0.78
// pictures of each storm: its particles never look the same twice
#define STORM_SHOTS 6

visibility_distances = [];
for "_i" from 1 to 50 do { visibility_distances pushBack _i };
for "_i" from 60 to 200 step 10 do { visibility_distances pushBack _i };
for "_i" from 250 to 500 step 50 do { visibility_distances pushBack _i };
visibility_distances append [600, 700, 800, 1000, 1300, 1600, 2000];

// nothing between the camera and the plates
visibility_fnc_isFree = {
    params ["_eye", "_bearing"];
    private _free = true;
    for "_angle" from -32 to 32 step 4 do {
        private _end = _eye getPos [1300, _bearing + _angle];
        _end set [2, _eye select 2];
        if ( terrainIntersectASL [_eye vectorAdd [0, 0, -12], _end vectorAdd [0, 0, -12]] ) exitWith { _free = false };
    };
    _free
};

// all pictures at one place. [start of the names, position, direction to try first]
visibility_fnc_place = {
    params ["_prefix", "_spot", "_dir"];
    private _isHigh = pictures_run getOrDefault ["places", false];
    private _altitude = (getTerrainHeightASL _spot) + ([HEIGHT_EYES, HEIGHT_PLACES] select _isHigh);
    private _eye = [_spot select 0, _spot select 1, _altitude];
    private _bearings = [];
    for "_i" from 0 to 35 do { _bearings pushBack (_dir + 10 * _i) };
    // at the height of the eyes only the runway is free
    private _free = if ( _isHigh ) then { _bearings select { [_eye, _x] call visibility_fnc_isFree } } else { [_dir] };
    if ( _free isEqualTo [] ) then { ["ERROR", "no free view", _prefix] call pictures_fnc_log; _free = [_dir] };
    private _bearing = _free select 0;
    ["check", "camera", _prefix + "altitude " + str _altitude, "direction " + str _bearing] call pictures_fnc_log;

    // close to the camera: the particles of a storm follow the player
    player setPosASL (_spot getPos [1, _bearing + 180] select [0, 2]) + [getTerrainHeightASL _spot];
    // not before: the player starts in the sea on some terrains, and would be out of breath in all pictures
    uiSleep 1;
    player enableSimulation false;
    [_eye, _bearing] call pictures_fnc_camera;

    // the script forgets the plates of the last place. The exposure is automatic again until it is measured
    ["place", _prefix] call pictures_fnc_log;
    setApertureNew [-1];

    // --- the plates, side by side so none is behind another one: the furthest in the middle, then to the right and left in turn
    private _plates = [];
    private _objects = [];
    private _sorted = +visibility_distances;
    _sorted sort false;
    {
        private _distance = _x;
        private _side = _bearing + PLATE_STEP * ceil (_forEachIndex / 2) * ([1, -1] select (_forEachIndex mod 2 == 1));
        private _size = _distance * tan PLATE_ANGLE;
        {
            _x params ["_name", "_colour", "_elevation"];
            private _position = _eye getPos [_distance, _side];
            _position set [2, _altitude + _distance * tan _elevation];
            // two of them back to back: only one side has the texture
            {
                private _class = ["UserTexture1m_F", "UserTexture10m_F"] select (_distance > 100);
                private _plate = createSimpleObject [_class, [0, 0, 0], true];
                _objects pushBack _plate;
                _plate setDir (_side + _x);
                _plate setPosASL (_position getPos [_x / 180 * 0.002 * _distance, _side] select [0, 2]) + [_position select 2];
                _plate setObjectTexture [0, format ["#(argb,8,8,3)color(%1,%1,%1,1,co)", _colour]];
                // last, because a new direction resets it
                _plate setObjectScale (_size / ([1, 10] select (_distance > 100)));
            } forEach [0, 180];
            _plates pushBack [_distance, _name, _position];

            if ( terrainIntersectASL [_eye, _position] ) then { ["check", "behind the ground", str _distance, _name] call pictures_fnc_log };
        } forEach [["black", 0, 0.4], ["grey", 0.5, 1.05]];
    } forEach _sorted;
    uiSleep 5;

    {
        _x params ["_distance", "_name", "_position"];
        private _screen = worldToScreen ASLToAGL _position;
        if ( _screen isEqualTo [] ) then { ["ERROR", "plate not on the screen", str _distance] call pictures_fnc_log; continue };
        [
            "plate", str _distance, _name,
            (((_screen select 0) - safeZoneXAbs) / safeZoneWAbs) toFixed 5, (((_screen select 1) - safeZoneY) / safeZoneH) toFixed 5
        ] call pictures_fnc_log;
    } forEach _plates;

    // the same exposure for every picture, a bit dark so the fog doesn't become plain white
    private _aperture = apertureParams select 0;
    ["check", "aperture", str apertureParams] call pictures_fnc_log;
    _aperture = _aperture * 1.3;
    setApertureNew [_aperture, _aperture, _aperture, 1];
    uiSleep 2;

    [_prefix + "clear"] call pictures_fnc_shot;

    // the fog of the mod, with its correction for the terrain
    {
        _x params ["_storm", "_intensity"];
        ["shots_" + _storm, 0, _intensity] call storm_core_fnc_request;
        uiSleep 2.5;
        [_prefix + format ["%1_%2", _storm, _intensity * 100], ["fogParams " + str fogParams, "sight " + str ([_altitude] call storm_core_fnc_getVisibility)]] call pictures_fnc_shot;
        [0] call storm_core_fnc_stop;
        waitUntil { isNil "storm_core_state" };
        uiSleep 1;
    } forEach ([[
        ["Even_350", 1], ["Even_130", 1], ["Even_55", 1], ["Even_25", 1], ["Layer_45", 1], ["Layer_25", 1], ["Layer_13", 1], ["Layer_13", 0.5]
    ], { format ["%1_%2", _x select 0, 100 * (_x select 1)] }] call pictures_fnc_only);

    // the engine itself: [density, decay, base above the camera]
    {
        _x params ["_value", "_decay", "_above"];
        0 setFog [_value, _decay, _altitude + _above];
        uiSleep 1;
        [_prefix + format ["%1_%2_%3", _value toFixed 2, _decay toFixed 4, _above], ["fogParams " + str fogParams, "sight " + str ([_altitude] call storm_core_fnc_getVisibility)]] call pictures_fnc_shot;
    } forEach ([[
        // the same everywhere
        [0.1, 0, 0], [0.2, 0, 0], [0.3, 0, 0], [0.4, 0, 0], [0.5, 0, 0], [0.6, 0, 0], [0.7, 0, 0], [0.8, 0, 0], [0.9, 0, 0], [1, 0, 0],
        // thinner with altitude: as dense as possible, for a sight of a few metres
        [1, 0.0157, 0], [1, 0.0157, 50], [1, 0.0157, 100], [1, 0.0157, 150], [1, 0.0157, 200], [1, 0.0157, 250],
        [0.7, 0.0157, 0], [0.7, 0.0157, 100], [0.7, 0.0157, 200],
        [0.4, 0.0157, 0], [0.4, 0.0157, 50], [0.4, 0.0157, 100], [0.4, 0.0157, 150], [0.4, 0.0157, 300], [0.4, 0.0157, 500], [0.4, 0.0157, 700],
        [0.2, 0.0157, 150], [0.2, 0.0157, 300],
        [0.5, 0.0079, 0], [0.5, 0.0079, 150], [0.5, 0.0079, 300], [0.5, 0.0079, 600], [0.5, 0.0079, 1000],
        [0.4, 0.0236, 100], [0.4, 0.0236, 300]
    ], { format ["%1_%2_%3", (_x select 0) toFixed 2, (_x select 1) toFixed 4, _x select 2] }] call pictures_fnc_only);

    0 setFog 0;
    uiSleep 1;

    // whole storms, as players see them
    {
        _x params ["_storm", "_intensity"];
        private _parts = _storm splitString "+";
        [_parts select 0, 0, _intensity, _parts select [1, count _parts]] call storm_core_fnc_request;
        // until the particles are there
        uiSleep 20;
        for "_i" from 1 to STORM_SHOTS do {
            [_prefix + format ["%1_%2_%3", _storm, _intensity * 100, _i], ["fogParams " + str fogParams]] call pictures_fnc_shot;
        };
        [0] call storm_core_fnc_stop;
        waitUntil { isNil "storm_core_state" };
        0 setFog 0;
        uiSleep 12;
    } forEach ([[
        ["Sandstorm", 1], ["Sandstorm+LessFog", 1], ["Snowstorm", 1], ["Snowstorm+LessFog", 1], ["Snowstorm+Bleak", 1]
    ], { format ["%1_%2", _x select 0, 100 * (_x select 1)] }] call pictures_fnc_only);

    { deleteVehicle _x } forEach _objects;
};

// The runway, and a low, a middle and a high place with a free view, from a grid over the terrain. [start of the names, position, direction]
visibility_fnc_places = {
    params ["_runway", "_dir"];
    private _grid = [];
    for "_i" from 4 to 36 do {
        for "_j" from 4 to 36 do {
            private _position = [worldSize * _i / 40, worldSize * _j / 40];
            private _altitude = getTerrainHeightASL _position;
            if ( _altitude > 3 && { _position distance2D _runway > 1500 } ) then { _grid pushBack [_altitude, _position] };
        };
    };
    _grid sort true;
    private _places = [["runway_", _runway, _dir]];
    {
        _x params ["_prefix", "_part"];
        private _middle = round (_part * (count _grid - 1));
        // the closest one in altitude with a free view
        private _order = [];
        { _order pushBack [abs (_forEachIndex - _middle), _x select 1] } forEach _grid;
        _order sort true;
        private _found = [];
        {
            private _position = _x select 1;
            private _eye = _position + [getTerrainHeightASL _position + HEIGHT_PLACES];
            for "_bearing" from 0 to 350 step 10 do {
                if ( [_eye, _bearing] call visibility_fnc_isFree ) exitWith { _found = [_prefix, _position, _bearing] };
            };
            if ( _found isNotEqualTo [] ) exitWith {};
        } forEach _order;
        if ( _found isEqualTo [] ) then { ["ERROR", "no place with a free view", _prefix] call pictures_fnc_log } else {
            ["check", "place", _prefix, str (_found select 1), "altitude " + str getTerrainHeightASL (_found select 1)] call pictures_fnc_log;
            _places pushBack _found;
        };
    } forEach [["low_", 0.05], ["middle_", 0.5], ["high_", 0.98]];
    _places
};

[] spawn {
    call pictures_fnc_ready;
    player hideObject true;
    // no lids in front of the camera
    storm_sfx_blink_set_strength = 0;

    setDate [2035, 6, 21, 10, 0];
    0 setFog 0;
    0 setOvercast 0.3;
    forceWeatherChange;
    setViewDistance 3000;
    setObjectViewDistance [3000, 0];

    // the values of all loaded terrains
    {
        if ( isNumber (_x >> "fogBeta0Max") ) then {
            ["check", "terrain", configName _x, "fogBeta0Min " + str getNumber (_x >> "fogBeta0Min"), "fogBeta0Max " + str getNumber (_x >> "fogBeta0Max"),
                "fogHeight " + str getNumber (_x >> "fogHeight"), "hazeFogCoef " + str getNumber (_x >> "hazeFogCoef"), "hazeDistCoef " + str getNumber (_x >> "hazeDistCoef")] call pictures_fnc_log;
        };
    } forEach ("true" configClasses (configFile >> "CfgWorlds"));

    ([] call pictures_fnc_runway) params ["_runway", "_dir"];
    if ( pictures_run getOrDefault ["places", false] ) then {
        { _x call visibility_fnc_place } forEach ([_runway, _dir] call visibility_fnc_places);
    } else {
        ["", _runway, _dir] call visibility_fnc_place;
    };

    0 setFog 0;
    call pictures_fnc_done;
};
