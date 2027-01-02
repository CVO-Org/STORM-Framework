/*
* Author: Zorn
* The weather part of the scenario (dedicated server, scheduled): a snowy mission, a snowstorm, rain instead of snow, and back.
* Only with the word "weather" in the options of tools\mptest-local.ps1. The mission starts with overcast 0.7, so it can snow on the
* clients at once.
* Called by mptest_fnc_scenario and uses its helpers (_fnc_ask, _fnc_check, _fnc_waitFor, _fnc_runner, _fnc_players, _fnc_clientUp)
* and _player1.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call mptest_fnc_scenarioWeather;
*
* Public: No
*/

#define JOIN_TIMEOUT 180
#define SPEED_MISSION 2.5
#define SPEED_STORM 6
#define SPEED_RAIN 25
// the snowstorm of the mod, in degrees: this much colder, and not warmer than the second one. Written down here, so a change of the mod shows
#define SNOW_COLDER -15
#define SNOW_MAX -2
// The clouds of the storm make it colder as well. The mod looks for that only once a minute, and then takes another minute to correct its
// change. Until then it is colder than it has to be, so the exact change is only checked after this many seconds
#define SETTLE_TIME 130
// The mod follows from 0.5 degrees on, and ACE rounds to 0.1
#define MAX_TOLERANCE 0.6
// For the change itself, because the temperature moves on between two looks of the mod
#define SHIFT_TOLERANCE 1

private _fnc_weatherJoin = {
    params ["_number", "_test"];
    private _before = call _fnc_players;
    (format ["START client%1", _number]) call _fnc_runner;
    private _joined = [{ ((call _fnc_players) - _before) isNotEqualTo [] }, JOIN_TIMEOUT] call _fnc_waitFor;
    [_test, _joined, format ["client %1 joined | %2", _number, _joined]] call _fnc_check;
    if ( !_joined ) exitWith { objNull };
    private _unit = ((call _fnc_players) - _before) select 0;
    [_unit] call _fnc_clientUp;
    uiSleep 5;
    _unit
};

private _fnc_weatherLeave = {
    params ["_number"];
    private _count = count (call _fnc_players);
    (format ["STOP client%1", _number]) call _fnc_runner;
    [{ count (call _fnc_players) < _count }, 60] call _fnc_waitFor;
};

// snapshot of a client, written to the log next to the one of the server
private _fnc_weather = {
    params ["_unit", "_test", "_name"];
    private _client = [_unit, "weather"] call _fnc_ask;
    [_test, "INFO", format ["2P %1 | %2 - server %3", _name, _client, call mptest_fnc_weatherSnapshot]] call mptest_fnc_log;
    _client
};

private _fnc_weatherParams = {
    params ["_unit", "_test", "_name", "_speed"];
    private _got = ([_unit, _test, _name] call _fnc_weather) param [4, -1];
    [_test, abs (_got - _speed) < 0.01, format ["%1 rain parameters | fall speed %2, expected %3", _name, _got, _speed]] call _fnc_check;
};

// the wind of a client against the one of the server, several times. The storm's own gusts come only from the server
private _fnc_weatherWind = {
    params ["_unit", "_test", "_name"];
    private _course = [];
    private _far = 0;
    for "_i" from 1 to 8 do {
        private _server = vectorMagnitude wind;
        private _client = ([_unit, "weather"] call _fnc_ask) param [6, -1];
        private _serverAfter = vectorMagnitude wind;
        // the answer takes a moment, in which a gust can change the wind of the server
        private _difference = (abs (_client - _server)) min (abs (_client - _serverAfter));
        _far = _far max _difference;
        _course pushBack format ["%1/%2", round (_client * 10) / 10, round (_server * 10) / 10];
        uiSleep 1.5;
    };
    [_test, "INFO", format ["2P %1 wind, client/server in m/s | %2", _name, _course]] call mptest_fnc_log;
    [_test, _far < 1.5, format ["%1 has the wind of the server, with its gusts | at most %2 m/s apart", _name, _far]] call _fnc_check;
};

// how much the storm has to change a temperature, in degrees
private _fnc_snowShift = { params ["_without"]; ((_without + SNOW_COLDER) min SNOW_MAX) - _without };

// ACE's temperature: the shift on the server, and the same temperature on a client. [unit, name, "settling", "settled" or "none" for no storm]
private _fnc_weatherTemperature = {
    params ["_unit", "_name", "_phase"];
    private _shift = missionNamespace getVariable ["ace_weather_temperatureShiftAPI", 999];
    private _server = missionNamespace getVariable ["ace_weather_currentTemperature", 999];
    private _client = ([_unit, "W05", _name] call _fnc_weather) param [9, 999];
    // the temperature that there would be without the storm right now
    private _without = _server - _shift;
    if ( _phase isEqualTo "settling" ) then {
        // cold enough, but not colder than with the change from before the storm and what the clouds have cooled since then
        private _coldest = _without + ([_temperatureBefore] call _fnc_snowShift) - SHIFT_TOLERANCE;
        ["W05", _server <= SNOW_MAX + MAX_TOLERANCE && { _server >= _coldest }, format ["%1 cold enough, and not too cold | %2, expected %3 to %4. Before the storm %5, without it now %6",
            _name, _server, _coldest, SNOW_MAX + MAX_TOLERANCE, _temperatureBefore, _without]] call _fnc_check;
    } else {
        private _isStorm = _phase isEqualTo "settled";
        private _expected = if ( _isStorm ) then { [_without] call _fnc_snowShift } else { 0 };
        ["W05", abs (_shift - _expected) < ([0.2, SHIFT_TOLERANCE] select _isStorm), format ["%1 shift | %2, expected %3", _name, _shift, _expected]] call _fnc_check;
    };
    ["W05", _server < 900 && { abs (_client - _server) < 1 }, format ["%1 temperature | client %2, server %3", _name, _client, _server]] call _fnc_check;
};

// ACE 3.21.3 and 3.21.4 lose the temperature once a change has finished. Counts that during the whole part
mptest_temperature = [0, 0];
private _temperatureLoop = [] spawn {
    while { true } do {
        uiSleep 1;
        mptest_temperature params ["_samples", "_lost"];
        private _isLost = ["ace_weather_temperatureShiftAPI", "ace_weather_currentTemperature", "ace_weather_currentHumidity"] findIf { isNil _x } > -1;
        mptest_temperature = [_samples + 1, _lost + ([0, 1] select _isLost)];
    };
};

// ---------------------------------------------------------------- snowy mission
["a3\data_f\snowflake4_ca.paa", 4, 0.01, 25, 0.05, 2.5, 0.5, 0.5, 0.07, 0.07, [1, 1, 1, 0.5], 0, 0.2, 0.5, 0.5, true, false] call BIS_fnc_setRain;
0 setRain 0.4;
uiSleep 15;
private _before = [_player1, "W01", "client 1 before"] call _fnc_weather;
private _temperatureBefore = missionNamespace getVariable ["ace_weather_currentTemperature", 999];
["W01", (_before param [1, 0]) > 0.5, format ["enough clouds on the client | overcast %1", _before param [1, 0]]] call _fnc_check;
["W01", missionNamespace getVariable ["ace_weather_enabled", false], "ACE's weather is on |"] call _fnc_check;
["W01", (_before param [4, 0]) isEqualTo SPEED_MISSION, format ["snow of the mission | fall speed %1", _before param [4, 0]]] call _fnc_check;

// ---------------------------------------------------------------- snowstorm
["mptest_storm_Snow", 60, 1] call storm_core_fnc_request;
private _stormStart = diag_tickTime;
uiSleep 4;
private _baseline = storm_fx_weather_baseline getOrDefault ["rainParams", []];
["W01", (_baseline param [5, 0]) isEqualTo SPEED_MISSION, format ["the server knows the rain parameters of the mission | %1", _baseline]] call _fnc_check;

for "_i" from 1 to 8 do {
    uiSleep 7;
    [_player1, "W01", format ["client 1 starting %1", _i]] call _fnc_weather;
};
uiSleep 8;
[_player1, "W01", "client 1 storm", SPEED_STORM] call _fnc_weatherParams;
private _storm = [_player1, "W01", "client 1 storm"] call _fnc_weather;
["W01", (_storm param [2, 0]) > 0.85, format ["client 1 heavy snow | rain %1", _storm param [2, 0]]] call _fnc_check;
(_storm param [7, []]) params [["_gusts", -1], ["_waves", -1]];
["W01", _gusts < 0.01 && { abs (_waves - 0.5) < 0.01 }, format ["client 1: the engine's gusts are off, waves | %1 and %2", _gusts, _waves]] call _fnc_check;
[_player1, "W01", "client 1"] call _fnc_weatherWind;
["W01", abs ((_storm param [3, 1]) - 0.25) < 0.05, format ["client 1 dry footsteps | humidity %1", _storm param [3, 1]]] call _fnc_check;
["W01", overcast > 0.97, format ["clouds of the server keep the duration | overcast %1", overcast]] call _fnc_check;
["W01", missionNamespace getVariable ["ace_weather_disableWindSimulation", false], format ["ACE's wind is paused | wind %1", wind]] call _fnc_check;

[_player1, "client 1 storm", "settling"] call _fnc_weatherTemperature;

// ---------------------------------------------------------------- client 6 joins during the storm
private _player6 = [6, "W02"] call _fnc_weatherJoin;
if ( isNull _player6 ) exitWith {};
[_player6, "W02", "late joiner", SPEED_STORM] call _fnc_weatherParams;
(([_player6, "W02", "late joiner"] call _fnc_weather) param [7, []]) params [["_lateGusts", -1], ["_lateWaves", -1]];
["W02", _lateGusts < 0.01 && { abs (_lateWaves - 0.5) < 0.01 }, format ["late joiner: the engine's gusts are off, waves | %1 and %2", _lateGusts, _lateWaves]] call _fnc_check;
[_player6, "W02", "late joiner"] call _fnc_weatherWind;

uiSleep ((_stormStart + SETTLE_TIME - diag_tickTime) max 0);
[_player6, "late joiner", "settled"] call _fnc_weatherTemperature;

// ---------------------------------------------------------------- rain instead of snow, for all of them
// the rain of the clients is some seconds behind the server, so a much shorter transition shows the switch
["mptest_storm_Rain", 60, 1] call storm_core_fnc_request;
uiSleep 28;
{
    _x params ["_unit", "_name"];
    private _rain = ([_unit, "W03", _name + " before the switch"] call _fnc_weather) param [2, 1];
    ["W03", _rain < 0.1, format ["%1 no rain at the switch | rain %2", _name, _rain]] call _fnc_check;
} forEach [ [_player1, "client 1"], [_player6, "client 6"] ];
uiSleep 40;
{
    _x params ["_unit", "_name"];
    [_unit, "W03", _name, SPEED_RAIN] call _fnc_weatherParams;
    private _lightnings = (([_unit, "W03", _name] call _fnc_weather) param [7, []]) param [2, -1];
    ["W03", abs (_lightnings - 0.5) < 0.01, format ["%1 lightnings | %2", _name, _lightnings]] call _fnc_check;
} forEach [ [_player1, "client 1"], [_player6, "client 6"] ];

// ---------------------------------------------------------------- stop: it snows as before
["mptest_storm_Snow", 10, 1] call storm_core_fnc_request;
uiSleep 15;
[30] call storm_core_fnc_stop;
["W04", [{ isNil "storm_core_state" }, 45] call _fnc_waitFor, "storm has ended | on the server"] call _fnc_check;
uiSleep 15;
{
    _x params ["_unit", "_name"];
    private _after = [_unit, "W04", _name + " after"] call _fnc_weather;
    ["W04", (_after param [4, 0]) isEqualTo SPEED_MISSION, format ["%1 snow of the mission | fall speed %2", _name, _after param [4, 0]]] call _fnc_check;
    ["W04", !(_after param [8, true]), format ["%1 no loop left |", _name]] call _fnc_check;
    (_after param [7, []]) params [["_gusts", 1], ["_waves", 1], ["_lightnings", 1]];
    ["W04", (_gusts max _waves max _lightnings) < 0.01, format ["%1 gusts, waves, lightnings | %2", _name, _after param [7, []]]] call _fnc_check;
    ["W04", abs ((_after param [2, 0]) - 0.4) < 0.12, format ["%1 amount of snow | %2", _name, _after param [2, 0]]] call _fnc_check;
} forEach [ [_player1, "client 1"], [_player6, "client 6"] ];
["W04", abs (overcast - (_before param [1, 0])) < 0.05, format ["clouds of the server | %1, client before the storm %2", overcast, _before param [1, 0]]] call _fnc_check;
["W04", !(missionNamespace getVariable ["ace_weather_disableWindSimulation", false]), "ACE's wind runs again |"] call _fnc_check;
private _jip = ["storm_fx_weather_rainParams", "storm_fx_weather_localValues", "storm_fx_wind_engineGusts"] select { !isNil { cba_events_eventNamespaceJIP getVariable _x } };
["W04", _jip isEqualTo [], format ["no JIP event left | %1", _jip]] call _fnc_check;

[_player1, "client 1 after the storm", "none"] call _fnc_weatherTemperature;
mptest_temperature params ["_samples", "_lost"];
terminate _temperatureLoop;
["W05", _lost isEqualTo 0 && { _samples > 100 }, format ["temperature never lost on the server | %1 of %2 samples", _lost, _samples]] call _fnc_check;

// ---------------------------------------------------------------- a storm without enough clouds, and a client that joins after all of it
// only for the warning, see "Not enough clouds" in the RPT of the server
["mptest_storm_NoClouds", 2, 1] call storm_core_fnc_request;
uiSleep 5;
[0] call storm_core_fnc_stop;
[6] call _fnc_weatherLeave;
private _player7 = [7, "W04"] call _fnc_weatherJoin;
if ( isNull _player7 ) exitWith {};
[_player7, "W04", "client 7 after the storm", SPEED_MISSION] call _fnc_weatherParams;
