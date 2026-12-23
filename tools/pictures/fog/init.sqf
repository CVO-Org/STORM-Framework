// Pictures of the fog presets on one terrain. tools\pictures.ps1 fog runs it: <terrain>_<spot>_<preset>_<intensity>
//   low    the lowest open ground near the middle of the terrain
//   high   the highest ground
//   air    300 m above the low spot, only for the dynamic fog
//   none   the same view without fog

call compile preprocessFileLineNumbers "common.sqf";
if !( hasInterface ) exitWith {};

fogshots_fnc_shot = {
    params ["_name"];
    uiSleep 1;
    [format ["%1_%2", toLowerANSI worldName, _name], ["fogParams " + str fogParams, "camera " + str (getPosASL fogshots_cam select 2)]] call pictures_fnc_shot;
};

// ends the storm and waits for the old fog
fogshots_fnc_stop = {
    [0] call storm_core_fnc_stop;
    waitUntil { isNil "storm_core_state" };
    uiSleep 1;
};

// [spot, position ASL of the camera, view direction, [[storm, intensity], ...]]
fogshots_fnc_spot = {
    params ["_spot", "_position", "_direction", "_storms"];
    fogshots_cam setPosASL _position;
    fogshots_cam camSetTarget (ASLToAGL (_position vectorAdd [1000 * sin _direction, 1000 * cos _direction, -40]));
    fogshots_cam camCommit 0;
    uiSleep 4;
    [_spot + "_none"] call fogshots_fnc_shot;
    {
        _x params ["_storm", "_intensity"];
        ["shots_" + _storm, 0, _intensity] call storm_core_fnc_request;
        uiSleep 1.5;
        [format ["%1_%2_%3", _spot, _storm, _intensity * 100]] call fogshots_fnc_shot;
        call fogshots_fnc_stop;
    } forEach ([_storms, { _x select 0 }] call pictures_fnc_only);
};

[] spawn {
    call pictures_fnc_ready;
    player hideObject true; // it stands where the camera is

    // fixed light and weather, so pictures of different runs compare. forceWeatherChange is fine here, it is no storm
    setDate [2035, 6, 21, 10, 0];
    0 setFog 0;
    0 setOvercast 0.3;
    forceWeatherChange;

    private _world = configFile >> "CfgWorlds" >> worldName;
    ["check", "world", worldName, "fogBeta0Min " + str getNumber (_world >> "fogBeta0Min"), "fogBeta0Max " + str getNumber (_world >> "fogBeta0Max"),
        "fogHeight " + str getNumber (_world >> "fogHeight"), "hazeFogCoef " + str getNumber (_world >> "hazeFogCoef"), "hazeDistCoef " + str getNumber (_world >> "hazeDistCoef")] call pictures_fnc_log;

    // --- the spots, from a grid over the middle of the terrain
    private _grid = [];
    for "_i" from 1 to 39 do {
        for "_j" from 1 to 39 do {
            private _position = [worldSize * _i / 40, worldSize * _j / 40];
            private _altitude = getTerrainHeightASL _position;
            if ( _altitude > 3 ) then { _grid pushBack [_altitude, _position] };
        };
    };
    _grid sort true;
    private _center = [worldSize / 2, worldSize / 2];
    private _high = (_grid select (count _grid - 1)) select 1;
    // lowest tenth, without trees around, closest to the middle
    private _lows = (_grid select [0, ceil (count _grid / 10)]) select { (nearestTerrainObjects [_x select 1, ["TREE", "SMALL TREE", "BUILDING", "HOUSE"], 40, false]) isEqualTo [] };
    if ( _lows isEqualTo [] ) then { _lows = [_grid select 0] };
    _lows = _lows apply { [(_x select 1) distance2D _center, _x select 1] };
    _lows sort true;
    private _low = (_lows select 0) select 1;
    ["check", "altitudes", "low " + str getTerrainHeightASL _low, "high " + str getTerrainHeightASL _high, "low at " + str _low, "high at " + str _high] call pictures_fnc_log;

    showCinemaBorder false;
    fogshots_cam = "camera" camCreate (_low + [100]);
    fogshots_cam cameraEffect ["internal", "back"];
    cameraEffectEnableHUD false;

    private _storms = [["Static_30", 1], ["Static_50", 1], ["Static_70", 1], ["Static_90", 1], ["Dynamic_20", 1], ["Dynamic_40", 1], ["Dynamic_40", 0.5]];
    private _fnc_ground = { private _position = +_this; _position set [2, (getTerrainHeightASL _this) + 3]; _position };

    // the fog follows the player, so it stands where the camera is
    player setPosASL (_low call _fnc_ground);
    // not before: the player starts in the sea on some terrains, and would be out of breath in all pictures
    uiSleep 1;
    player enableSimulation false;
    ["low", _low call _fnc_ground, _low getDir _center, _storms] call fogshots_fnc_spot;

    private _air = _low call _fnc_ground;
    _air set [2, (_air select 2) + 300];
    ["air", _air, _low getDir _center, [["Dynamic_40", 1]]] call fogshots_fnc_spot;

    player setPosASL (_high call _fnc_ground);
    ["high", _high call _fnc_ground, _high getDir _center, _storms + [["Dynamic_40_up115", 1], ["Dynamic_40_up230", 1]]] call fogshots_fnc_spot;

    // --- the base altitude over the sea: it must not go below sea level
    private _sea = [];
    for "_i" from 1 to 39 do {
        for "_j" from 1 to 39 do {
            private _position = [worldSize * _i / 40, worldSize * _j / 40];
            if ( getTerrainHeightASL _position < -20 ) then { _sea pushBack [getTerrainHeightASL _position, _position] };
        };
    };
    if ( _sea isNotEqualTo [] ) then {
        _sea sort true;
        private _position = (_sea select 0) select 1;
        player setPosASL (_position + [0]);
        ["shots_Dynamic_40", 0, 1] call storm_core_fnc_request;
        uiSleep 2;
        ["check", "sea", "ground " + str getTerrainHeightASL _position, "base " + str (fogParams select 2) + ", expected 180"] call pictures_fnc_log;
        call fogshots_fnc_stop;
    };

    // --- temperature with the settings of this PC: nothing may break if ACE's weather is off
    private _fnc_temperature = { str (missionNamespace getVariable ["ace_weather_currentTemperature", "none"]) + ", shift " + str (missionNamespace getVariable ["ace_weather_temperatureShiftAPI", "none"]) };
    ["check", "ace_weather_enabled", str ace_weather_enabled, "temperature before " + call _fnc_temperature] call pictures_fnc_log;
    ["shots_Cold", 2, 1] call storm_core_fnc_request;
    uiSleep 12;
    ["check", "temperature during the storm", call _fnc_temperature] call pictures_fnc_log;
    [2] call storm_core_fnc_stop;
    uiSleep 12;
    ["check", "temperature after the storm", call _fnc_temperature, "nothing left " + str isNil "storm_fx_weather_temperature"] call pictures_fnc_log;

    fogshots_cam cameraEffect ["terminate", "back"];
    camDestroy fogshots_cam;
    call pictures_fnc_done;
};
