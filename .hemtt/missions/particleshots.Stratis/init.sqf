// Particle shots: the particle presets in game, in Screenshots\storm_particles\<name>.png:
//   foot_none                     the scene without a storm
//   foot_<preset>_<intensity>     every preset, standing still
//   foot_Snow_100_<seconds>       snow at full intensity over time: it must not come and go in waves
//   car_, heli_, jet_<storm>_out  on the move, from outside
//   car_, heli_, jet_<storm>_in   the same from the inside
// The RPT gets "[storm][particleshots] ..." lines: one "shot|<name>|true" per picture, "done|true" at the end.
// Screenshots need HDR quality >= 16 and no -profiles parameter. The screenshot command leaves out the UI.
//
// Run it chained last, after a modset:  hemtt launch default particleshots

if !( hasInterface ) exitWith {};

// the backslash written as a character code, so no tool reads it as an escape
#define FOLDER ("storm_particles" + toString [92])
#define WIND [4, 4, true]

particleshots_fnc_log = { diag_log text ("[storm][particleshots] " + (_this joinString "|")); };

// a moment for the motion blur to settle, and a few frames after the shot, as the file is written a few frames later
particleshots_fnc_shot = {
    params ["_name"];
    uiSleep 0.6;
    private _ok = screenshot (FOLDER + _name + ".png");
    if !( _ok ) then { ["ERROR", "screenshot failed", _name] call particleshots_fnc_log; };
    private _frame = diag_frameNo;
    waitUntil { diag_frameNo > _frame + 2 };
    ["shot", _name, str _ok, "fps " + str round diag_fps, "wind " + str wind] call particleshots_fnc_log;
    _ok
};

// ends the storm and moves the player away from the particles that are still in the air
particleshots_fnc_next = {
    [0] call storm_core_fnc_stop;
    waitUntil { isNil "storm_core_state" };
    particleshots_spot = (particleshots_spot + 1) mod 2;
    player setPosATL ((getPosATL particleshots_runway) getPos [[-350, 350] select particleshots_spot, particleshots_dir]);
    player setDir (particleshots_dir + 40);
};

[] spawn {
    waitUntil { missionNamespace getVariable ["cba_settings_ready", false] };
    waitUntil { !isNull player && { time > 1 } };
    uiSleep 1;

    // fixed light and weather, so pictures of different runs compare. forceWeatherChange is fine here, it is no storm
    setDate [2035, 6, 21, 10, 0];
    0 setFog 0;
    0 setOvercast 0.3;
    forceWeatherChange;
    ace_weather_windSimulation = false;
    storm_fx_particle_set_adaptive = false; // saving a picture makes the frame rate drop
    setWind WIND;
    player allowDamage false;

    // --- scene: the runway, with the hills behind it
    private _world = configFile >> "CfgWorlds" >> worldName;
    private _ils = getArray (_world >> "ilsDirection");
    particleshots_dir = ((_ils select 0) atan2 (_ils select 2)) + 180;
    private _start = getArray (_world >> "ilsPosition");
    particleshots_runway = "Land_HelipadEmpty_F" createVehicleLocal [0, 0, 0];
    particleshots_runway setPosATL (_start getPos [450, particleshots_dir]);
    particleshots_spot = 0;
    player switchCamera "EXTERNAL";
    call particleshots_fnc_next;
    uiSleep 3;
    ["foot_none"] call particleshots_fnc_shot;

    // --- standing still: [storm, seconds until the air is full, intensities]
    {
        _x params ["_storm", "_seconds", "_intensities"];
        {
            ["shots_" + _storm, 0, _x] call storm_core_fnc_request;
            uiSleep _seconds;
            [format ["foot_%1_%2", _storm, _x * 100]] call particleshots_fnc_shot;
        } forEach _intensities;
        call particleshots_fnc_next;
        uiSleep 1;
    } forEach [
        ["Dust_35",      30, [0.25, 0.5, 1]],
        ["Dust_50",      30, [1]],
        ["Dust_100",     30, [1]],
        ["SnowBurst_35", 30, [0.5, 1]],
        ["SnowBurst_50", 30, [1]],
        ["SnowBurst_75", 30, [1]],
        ["Branches",     25, [0.25, 0.5, 1]],
        ["Snow",         10, [0.25, 0.5]],
        ["Snow_25",      12, [1]],
        ["Sandstorm",    30, [0.5, 1]]
    ];

    // --- snow over time
    ["shots_Snow", 0, 1] call storm_core_fnc_request;
    {
        uiSleep 6;
        [format ["foot_Snow_100_%1", _x]] call particleshots_fnc_shot;
    } forEach [6, 12, 18, 24, 30, 36, 42];
    call particleshots_fnc_next;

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
            }, 0, [_vehicle, _speed, _height, getPosASL _vehicle, time]] call CBA_fnc_addPerFrameHandler;

            ["shots_" + _storm, 0, 1] call storm_core_fnc_request;
            _vehicle switchCamera "EXTERNAL";
            uiSleep 16;
            [format ["%1_%2_out", _name, _storm]] call particleshots_fnc_shot;
            _vehicle switchCamera "INTERNAL";
            uiSleep 0.5;
            [format ["%1_%2_in", _name, _storm]] call particleshots_fnc_shot;
            ["vehicle", _name, "velocity " + str velocity _vehicle, "height " + str (getPosATL _vehicle select 2), "travelled " + str (_vehicle distance2D _from)] call particleshots_fnc_log;

            [_handle] call CBA_fnc_removePerFrameHandler;
            moveOut player;
            deleteVehicle _vehicle;
            player setVelocity [0, 0, 0];
            call particleshots_fnc_next;
            // dust stays in the air for up to 40 seconds and would be in the next pictures
            uiSleep ([10, 40] select ( _storm == "Sandstorm" ));
        } forEach ["Snow", "Sandstorm"];
    } forEach [
        ["car",  "B_MRAP_01_F",          20,  0,   300 ],
        ["heli", "B_Heli_Light_01_F",    55,  80,  900 ],
        ["jet",  "B_Plane_CAS_01_dynamicLoadout_F", 180, 300, 2900]
    ];

    ["done", "true"] call particleshots_fnc_log;
    // flag for init3DEN.sqf: the editor quits the game once the preview has ended
    uiNamespace setVariable ["particleshots_done", true];
    endMission "END1";
    uiSleep 10;
    forceEnd;
};
