// Pictures of the particle presets. tools\pictures.ps1 particles runs it:
//   foot_none                     the scene without a storm
//   foot_<preset>_<intensity>     every preset, standing still
//   foot_Snow_100_<seconds>       snow at full intensity over time: it must not come and go in waves
//   car_, heli_, jet_<storm>_out  on the move, from outside
//   car_, heli_, jet_<storm>_in   the same from the inside

call compile preprocessFileLineNumbers "common.sqf";
if !( hasInterface ) exitWith {};

#define WIND [4, 4, true]

// ends the storm and moves the player away from the particles that are still in the air
particleshots_fnc_next = {
    [0] call storm_core_fnc_stop;
    waitUntil { isNil "storm_core_state" };
    particleshots_spot = (particleshots_spot + 1) mod 2;
    player setPosATL ((getPosATL particleshots_runway) getPos [[-350, 350] select particleshots_spot, particleshots_dir]);
    player setDir (particleshots_dir + 40);
    private _position = getPosASL player getPos [5, particleshots_dir + 220];
    _position set [2, (getPosASL player select 2) + 2.2];
    [_position, particleshots_dir + 40, 2] call pictures_fnc_camera;
};

[] spawn {
    call pictures_fnc_ready;

    // fixed light and weather, so pictures of different runs compare. forceWeatherChange is fine here, it is no storm
    setDate [2035, 6, 21, 10, 0];
    0 setFog 0;
    0 setOvercast 0.3;
    forceWeatherChange;
    setWind WIND;

    // --- scene: the runway, with the hills behind it
    ([] call pictures_fnc_runway) params ["_position", "_direction"];
    particleshots_dir = _direction;
    particleshots_runway = "Land_HelipadEmpty_F" createVehicleLocal [0, 0, 0];
    particleshots_runway setPosATL _position;
    particleshots_spot = 0;
    call particleshots_fnc_next;
    uiSleep 3;
    ["foot_none"] call pictures_fnc_shot;

    // --- standing still: [storm, seconds until the air is full, intensities]
    {
        _x params ["_storm", "_seconds", "_intensities"];
        {
            ["shots_" + _storm, 0, _x] call storm_core_fnc_request;
            uiSleep _seconds;
            [format ["foot_%1_%2", _storm, _x * 100]] call pictures_fnc_shot;
        } forEach _intensities;
        call particleshots_fnc_next;
        uiSleep 1;
    } forEach ([[
        ["Dust_35",      30, [0.25, 0.5, 1]],
        ["Dust_50",      30, [1]],
        ["Dust_100",     30, [1]],
        ["SnowBurst_35", 30, [0.5, 1]],
        ["SnowBurst_50", 30, [1]],
        ["SnowBurst_75", 30, [1]],
        ["Branches",     25, [0.25, 0.5, 1]],
        ["Snow",         10, [0.25, 0.5]],
        ["Snow_25",      12, [1]],
        ["Sandstorm",    30, [0.5, 1]],
        ["Sand_Band_Own",  10, [0.5, 1]],
        ["Dust_Cloud_Own", 20, [0.5, 1]]
    ], { _x select 0 }] call pictures_fnc_only);

    // --- snow over time
    if ( [["Snow"]] call pictures_fnc_only isNotEqualTo [] ) then {
        ["shots_Snow", 0, 1] call storm_core_fnc_request;
        {
            // a picture takes about 3 of the 6 seconds
            uiSleep 3.4;
            [format ["foot_Snow_100_%1", [_x, "0" + str _x] select (_x < 10)]] call pictures_fnc_shot;
        } forEach [6, 12, 18, 24, 30, 36, 42];
        call particleshots_fnc_next;
    };

    // --- own sand streaks over time: one still can't show whether single streaks move. A picture every 3.4 s or so
    if ( [["Own_Burst"]] call pictures_fnc_only isNotEqualTo [] ) then {
        ["shots_Sand_Band_Own", 0, 1] call storm_core_fnc_request;
        uiSleep 8;
        {
            [format ["foot_Own_Burst_%1", _x]] call pictures_fnc_shot;
            uiSleep 0.4;
        } forEach [1, 2, 3, 4, 5];
        call particleshots_fnc_next;
    };

    // --- own textures: are they drawn at all? One particle source each, 15 m in front of the player, as STORM uses
    // them. From left to right: a white ball and the square of the game, our band model with 4 and 1 picture per row,
    // our cloud model, and our class of the bands. All but the class the same: dark, alpha 1, 2 m, standing still
    if ( [["Own_Diag"]] call pictures_fnc_only isNotEqualTo [] ) then {
        private _sources = [];
        {
            _x params ["_shape", "_side"];
            private _source = "#particlesource" createVehicleLocal [0, 0, 0];
            _source setPosATL (player modelToWorld [_side, 15, 0.5]);
            if ( _shape isEqualType "" ) then {
                _source setParticleClass _shape;
            } else {
                _source setParticleParams [_shape, "", "Billboard", 1, 20, [0, 0, 0], [0, 0, 0], 0, 1.275, 1, 0,
                    [2], [[0.25, 0.2, 0.15, 1]], [1000], 0, 0, "", "", _source];
            };
            // the class spreads its bands 25 m around the source, so it needs more of them
            _source setDropInterval ([0.5, 0.02] select (_shape isEqualType ""));
            _sources pushBack _source;
            ["check", "own diag", str _shape, "source at " + str getPosATL _source, "player at " + str getPosATL player] call pictures_fnc_log;
        } forEach [
            [["\A3\data_f\cl_basic", 1, 0, 1, 0], -6],
            [["\A3\data_f\ParticleEffects\Universal\Universal", 16, 12, 8, 0], -3.6],
            [["\zrn\storm\addons\fx_particle\data\sand_bands.p3d", 4, 0, 1, 0], -1.2],
            [["\zrn\storm\addons\fx_particle\data\sand_bands.p3d", 1, 0, 1, 0], 1.2],
            [["\zrn\storm\addons\fx_particle\data\clouds.p3d", 4, 0, 1, 0], 3.6],
            ["storm_fx_particle_Sand_Band_Own", 6]
        ];
        uiSleep 5;
        ["foot_Own_Diag"] call pictures_fnc_shot;
        { deleteVehicle _x } forEach _sources;
        call particleshots_fnc_next;
    };

    // --- own textures close up: does a band particle draw one picture of the 4 x 4 sheet, or the whole sheet?
    // One source each, 6 m in front of the player. From left to right: our band class as STORM uses it (with the
    // shape and picture settings of storm_fx_particle_Sand_Band_Own, but dark, alpha 1 and still), our band model
    // with 4 pictures per row, and the same model with 1 picture per row, which must show the whole sheet.
    // A source every 0.5 s: the first particle of a model the game hasn't loaded yet is not drawn
    if ( [["Own_Close"]] call pictures_fnc_only isNotEqualTo [] ) then {
        private _sources = [];
        {
            _x params ["_shape", "_side"];
            private _source = "#particlesource" createVehicleLocal [0, 0, 0];
            _source setPosATL (player modelToWorld [_side, 6, 1.2]);
            if ( _shape isEqualType "" ) then {
                _source setParticleClass _shape;
            } else {
                _source setParticleParams [_shape, "", "Billboard", 1, 20, [0, 0, 0], [0, 0, 0], 0, 1.275, 1, 0,
                    [2], [[0.25, 0.2, 0.15, 1]], [1000], 0, 0, "", "", _source];
            };
            _source setDropInterval 0.5;
            _sources pushBack _source;
            ["check", "own close", str _shape, "source at " + str getPosATL _source, "player at " + str getPosATL player] call pictures_fnc_log;
        } forEach [
            ["storm_fx_particle_Sand_Band_Own_Check", -3],
            [["\zrn\storm\addons\fx_particle\data\sand_bands.p3d", 4, 0, 1, 0], 0],
            [["\zrn\storm\addons\fx_particle\data\sand_bands.p3d", 1, 0, 1, 0], 3]
        ];
        uiSleep 6;
        ["foot_Own_Close"] call pictures_fnc_shot;
        { deleteVehicle _x } forEach _sources;
        call particleshots_fnc_next;
    };

    // --- on the move: [name, class, speed in m/s, height in m, metres before the runway]
    {
        _x params ["_name", "_class", "_speed", "_height", "_before"];
        {
            private _storm = _x;
            private _from = (getPosATL particleshots_runway) getPos [_before, particleshots_dir + 180];
            private _vehicle = createVehicle [_class, [0, 0, 1000], [], 0, ["NONE", "FLY"] select ( _height > 0 )];
            _vehicle allowDamage false;
            _vehicle setDir particleshots_dir;
            _vehicle setPosATL [_from select 0, _from select 1, 0.2 + _height];
            player moveInDriver _vehicle;
            _vehicle engineOn true;

            particleshots_outside = true;
            private _handle = [{
                (_this select 0) params ["_vehicle", "_speed", "_height", "_start", "_startTime"];
                private _velocity = [_speed * sin particleshots_dir, _speed * cos particleshots_dir, 0];
                if ( _height > 0 ) then {
                    // calculated from the start: a position read from the aircraft and set again holds it in place
                    _vehicle setPosASL (_start vectorAdd (_velocity vectorMultiply (time - _startTime)));
                    _vehicle setVectorDirAndUp [vectorNormalized _velocity, [0, 0, 1]];
                } else {
                    _velocity set [2, velocity _vehicle select 2];
                };
                _vehicle setVelocity _velocity;
                if ( particleshots_outside ) then { [_vehicle, 12, 4, -8] call pictures_fnc_followCamera };
            }, 0, [_vehicle, _speed, _height, getPosASL _vehicle, time]] call CBA_fnc_addPerFrameHandler;

            ["shots_" + _storm, 0, 1] call storm_core_fnc_request;
            uiSleep 16;
            [format ["%1_%2_out", _name, _storm]] call pictures_fnc_shot;
            particleshots_outside = false;
            call pictures_fnc_endCamera;
            _vehicle switchCamera "INTERNAL";
            uiSleep 0.5;
            [format ["%1_%2_in", _name, _storm]] call pictures_fnc_shot;
            ["check", _name, "velocity " + str velocity _vehicle, "height " + str (getPosATL _vehicle select 2), "travelled " + str (_vehicle distance2D _from)] call pictures_fnc_log;

            [_handle] call CBA_fnc_removePerFrameHandler;
            moveOut player;
            deleteVehicle _vehicle;
            player setVelocity [0, 0, 0];
            call particleshots_fnc_next;
            // dust stays in the air for up to 40 seconds and would be in the next pictures
            uiSleep ([10, 40] select ( _storm == "Sandstorm" ));
        } forEach ([["Snow", "Sandstorm"]] call pictures_fnc_only);
    } forEach [
        ["car",  "B_MRAP_01_F",          20,  0,   300 ],
        ["heli", "B_Heli_Light_01_F",    55,  80,  900 ],
        ["jet",  "B_Plane_CAS_01_dynamicLoadout_F", 180, 300, 2900]
    ];

    call pictures_fnc_done;
};
