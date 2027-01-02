/*
* Author: Zorn
* The bird part of the scenario (dedicated server, scheduled): all clients know the same flocks and work out the same calls and
* the same path, one disturbance is one flight, a flock stays away while it is afraid and comes home when it is calm, a storm
* drives the flocks away, a player who joins while a flock flies sees it, several flocks in the air cost no frames, and in
* the end no flock, bird or handler is left. Only with the word "birds" in the options of tools\mptest-local.ps1.
* VR has no trees: invisible helipads stand in for them, and the scenario says which one a flock finds. The birds stay off, the
* flocks are set like a script would. What frightens a flock and how much is the part of the autotest (avifaunaFright).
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
* call mptest_fnc_scenarioBirds;
*
* Public: No
*/

#define JOIN_TIMEOUT 180
// metres from client 1 to the stand-ins for trees: inside "radius" of CfgStorm_Avifauna, and so far apart that a flock
// doesn't take its neighbour with it
#define RING 150
// seconds of the flight that a player who joins late has to see
#define LONG_FLIGHT 420

if ( isNull _player1 ) exitWith { ["B01", false, "client 1 is there | no"] call _fnc_check };
[{ isNil "storm_core_state" }, 15] call _fnc_waitFor;

// ---------------------------------------------------------------- a second client, if no other part has left one behind
if ( count (call _fnc_players) < 2 ) then {
    "START client9" call _fnc_runner;
    [{ count (call _fnc_players) >= 2 }, JOIN_TIMEOUT] call _fnc_waitFor;
};
private _player2 = ((call _fnc_players) - [_player1]) param [0, objNull];
["B01", !isNull _player2, format ["second client | %1", _player2]] call _fnc_check;
if ( isNull _player2 ) exitWith {};
[_player2] call _fnc_clientUp;
uiSleep 5;
private _clients = [[_player1, "client 1"], [_player2, "client 2"]];
["B01", _player1 distance _player2 < 100, format ["both players are in one place | %1 m apart", _player1 distance _player2]] call _fnc_check;

// ---------------------------------------------------------------- helpers
private _centre = getPosATL _player1;
private _objects = [];
// a stand-in for a plant: [plant, [where the birds sit ASL, height]]
private _fnc_plant = {
    params ["_direction", "_distance", ["_height", 20]];
    private _plant = createVehicle ["Land_HelipadEmpty_F", _centre getPos [_distance, _direction], [], 0, "CAN_COLLIDE"];
    _objects pushBack _plant;
    [_plant, [(getPosASL _plant) vectorAdd [0, 0, _height * 0.8], _height]]
};
// what the server tells every machine: [name, value] of every flock
private _fnc_entries = {
    private _namespace = missionNamespace getVariable ["storm_fx_avifauna_flocks", objNull];
    if ( isNull _namespace ) exitWith { [] };
    private _names = (allVariables _namespace) select { (_x select [0, 6]) isEqualTo "flock_" && { !isNil { _namespace getVariable _x } } };
    _names sort true;
    _names apply { [_x, _namespace getVariable _x] }
};
private _fnc_read = {
    params ["_unit", ["_slots", 0]];
    [_unit, "birds", ["read", _slots]] call _fnc_ask
};
// a client knows the same flocks as the server. A value can change between the two looks, so it may take three
private _fnc_same = {
    params ["_unit"];
    private _result = [false, 0, 0];
    for "_try" from 1 to 3 do {
        private _got = ([_unit] call _fnc_read) param [1, []];
        private _entries = call _fnc_entries;
        _result = [_got isEqualTo _entries, count _got, count _entries];
        if ( _result select 0 ) exitWith {};
        uiSleep 2;
    };
    _result
};
private _fnc_name = { format ["flock_%1", _this get "id"] };
private _fnc_flocks = { values storm_fx_avifauna_record };
// all flocks sit at home and are calm
private _fnc_home = { (call _fnc_flocks) findIf { (_x get "level") isNotEqualTo 0 || { (_x get "flight") isNotEqualTo [] } } < 0 };
private _fnc_start = { { [_x select 0, "birds", ["start"]] call _fnc_ask } forEach _clients };

// the values of the server that the part changes, and what they were
private _config = [] call storm_fx_avifauna_fnc_getConfig;
private _kinds = _config get "kinds";
private _saved = [];
private _fnc_set = {
    params ["_map", "_key", "_value"];
    _saved pushBack [_map, _key, _map get _key];
    _map set [_key, _value];
};
private _find = storm_fx_avifauna_definition get "findPlants";
mptest_birdsFree = [];
storm_fx_avifauna_definition set ["findPlants", { +mptest_birdsFree }];
private _airMax = missionNamespace getVariable "storm_fx_avifauna_set_airMax";

// ---------------------------------------------------------------- B01: the same flocks and the same calls for everyone
private _homes = [[0, RING], [120, RING]] apply { _x call _fnc_plant };
private _flocks = [];
isNil { _flocks = _homes apply { ["group", _x select 0, _x select 1, true] call storm_fx_avifauna_fnc_addFlock } };
_flocks params ["_flockA", "_flockB"];
// a bird tree that a client sets: the public function, over the network
private _treeC = ([240, RING] call _fnc_plant) select 0;
[_player2, "birds", ["tree", _treeC]] call _fnc_ask;
[{ count (call _fnc_flocks) >= 3 && { (call _fnc_flocks) findIf { !(_x get "isPublic") } < 0 } }, 20] call _fnc_waitFor;
private _flockC = ((call _fnc_flocks) select { (_x get "home") isEqualTo _treeC }) param [0, createHashMap];
["B01", count (call _fnc_flocks) isEqualTo 3 && { (call _fnc_flocks) findIf { !(_x get "isPublic") } < 0 },
    format ["three flocks, and the server tells of all | %1 flocks, told %2", count (call _fnc_flocks), (call _fnc_flocks) apply { _x get "isPublic" }]] call _fnc_check;
["B01", (_flockC getOrDefault ["kind", ""]) isEqualTo "pair" && { (_flockC getOrDefault ["count", 0]) isEqualTo 2 },
    format ["a bird tree set by client 2 is a flock of the server | kind %1, %2 birds", _flockC getOrDefault ["kind", ""], _flockC getOrDefault ["count", 0]]] call _fnc_check;
if ( count _flockC isEqualTo 0 ) exitWith { ["B01", false, "the rest of the bird part | left out, it needs the flock of the bird tree"] call _fnc_check };
uiSleep 3;

{
    _x params ["_unit", "_name"];
    ([_unit] call _fnc_same) params ["_same", "_got", "_expected"];
    ["B01", _same && { _got isEqualTo 3 }, format ["%1 knows the same flocks as the server | %2 of %3", _name, _got, _expected]] call _fnc_check;
} forEach _clients;

private _slot = round (CBA_missionTime / 4);
private _slots = [];
for "_i" from 1 to 15 do { _slots pushBack (_slot + _i) };
private _reads = _clients apply { [_x select 0, _slots] call _fnc_read };
private _calls = _reads apply { _x param [4, []] };
private _count = 0;
{ _count = _count + count _x } forEach (_calls select 0);
["B01", _count > 0 && { (_calls select 0) isEqualTo (_calls select 1) }, format ["both clients work out the same calls for the next minute | %1 calls, the same: %2", _count, (_calls select 0) isEqualTo (_calls select 1)]] call _fnc_check;
["B01", (_reads findIf { !(_x param [6, false]) }) < 0, format ["the client part runs on both | %1", _reads apply { _x param [6, false] }]] call _fnc_check;

// ---------------------------------------------------------------- B02: one disturbance, one flight, the same path
call _fnc_start;
private _near = [60, RING] call _fnc_plant;
mptest_birdsFree = [_near];
private _level = 0;
isNil { _level = [_flockA, 2, getPosASL (_homes select 0 select 0), "shot"] call storm_fx_avifauna_fnc_frighten };
private _flightA = +(_flockA get "flight");
private _nameA = _flockA call _fnc_name;
["B02", _level > 0 && { _flightA isNotEqualTo [] }, format ["a shot next to a flock | level %1, flight '%2' of %3 s", _level, _flightA param [0, ""], _flightA param [4, 0]]] call _fnc_check;
uiSleep 5;
{
    _x params ["_unit", "_name"];
    ([_unit] call _fnc_read) params [["_takeOffs", []], "", ["_time", 0], ["_shows", []], "", "", "", "", ["_wrong", -1]];
    private _clock = _time - CBA_missionTime;
    ["B02", (_takeOffs apply { [_x select 0, _x select 2] }) isEqualTo [[_nameA, _flightA param [0, ""]]], format ["%1 was told of one take-off | %2", _name, _takeOffs]] call _fnc_check;

    ((_shows select { (_x select 0) isEqualTo _nameA }) param [0, []]) params ["", ["_birds", 0], ["_all", 0], ["_middle", [0, 0, 0]], ["_mean", [0, 0, 0]]];
    private _expected = [_flockA get "position", _flightA, _flockA get "seed", _time] call storm_fx_avifauna_fnc_getPosition;
    ["B02", _birds isEqualTo (_flockA get "count") && { _all isEqualTo _birds }, format ["%1 shows every bird of the flock | %2 of %3", _name, _birds, _flockA get "count"]] call _fnc_check;
    ["B02", _middle distance _expected < 0.1, format ["%1 works out the same place as the server | %2 m apart, its clock %3 s off", _name, _middle distance _expected, _clock]] call _fnc_check;
    ["B02", _mean distance _expected < 30, format ["%1 has its birds around that place | %2 m", _name, _mean distance _expected]] call _fnc_check;
    ["B02", _wrong isEqualTo 0, format ["%1 every bird is a crow of this machine alone | %2 are not", _name, _wrong]] call _fnc_check;
} forEach _clients;

[{ (_flockA get "flight") isEqualTo [] }, 40] call _fnc_waitFor;
uiSleep 5;
private _entryA = (missionNamespace getVariable ["storm_fx_avifauna_flocks", objNull]) getVariable [_nameA, []];
["B02", (_entryA param [6, [0]]) isEqualTo [] && { (_entryA param [5, []]) isEqualTo ((_near select 1) select 0) }, format ["the flock sits in the plant nearby | flight %1, %2 m from it", _entryA param [6, [0]], (_entryA param [5, [0, 0, 0]]) distance ((_near select 1) select 0)]] call _fnc_check;
{
    _x params ["_unit", "_name"];
    ([_unit] call _fnc_read) params [["_takeOffs", []], "", "", ["_shows", []], "", ["_isMoving", true], "", ["_left", -1]];
    ["B02", count _takeOffs isEqualTo 1, format ["%1 still one take-off after the landing | %2", _name, count _takeOffs]] call _fnc_check;
    ["B02", _shows isEqualTo [] && { !_isMoving } && { _left isEqualTo 0 }, format ["%1 no bird and no handler left after the landing | shows %2, moving %3, birds left %4", _name, _shows apply { _x select 0 }, _isMoving, _left]] call _fnc_check;
    ([_unit] call _fnc_same) params ["_same", "_count", "_entries"];
    ["B02", _same, format ["%1 knows where the flock sits now | %2 of %3 flocks", _name, _count, _entries]] call _fnc_check;
} forEach _clients;

// ---------------------------------------------------------------- B03: away while it is afraid, home when it is calm
uiSleep 6;
["B03", (_flockA get "level") > 0 && { (_flockA get "flight") isEqualTo [] }, format ["a flock that is afraid stays away | level %1, flies %2", _flockA get "level", (_flockA get "flight") isNotEqualTo []]] call _fnc_check;

// further away, to a retreat
{ [_kinds get _x, "retreatmin", 100] call _fnc_set; [_kinds get _x, "retreatmax", 600] call _fnc_set } forEach ["group", "pair"];
private _retreat = [180, 2 * RING] call _fnc_plant;
mptest_birdsFree = [_retreat];
private _flightB = [];
isNil { _flightB = [_flockB, 3, getPosASL (_homes select 1 select 0), false] call storm_fx_avifauna_fnc_takeOff };
private _nameB = _flockB call _fnc_name;
["B03", (_flightB param [0, ""]) isEqualTo "retreat", format ["a flock goes to a retreat | flight '%1' of %2 s", _flightB param [0, ""], _flightB param [4, 0]]] call _fnc_check;
[{ (_flockB get "flight") isEqualTo [] }, 90] call _fnc_waitFor;
uiSleep 3;
["B03", (_flockB get "level") isEqualTo 3 && { (_flockB get "position") isEqualTo ((_retreat select 1) select 0) }, format ["it sits at the retreat | level %1, %2 m from it", _flockB get "level", (_flockB get "position") distance ((_retreat select 1) select 0)]] call _fnc_check;

// the fright of flocks and places halves every 3 s from here on, until the end of the part
[_config, "halflife", 3] call _fnc_set;
[_fnc_home, 120] call _fnc_waitFor;
uiSleep 5;
["B03", call _fnc_home && { [_flockA, _flockB] findIf { (_x get "position") isNotEqualTo (_x get "homePosition") } < 0 },
    format ["both flocks come home when it is calm | levels %1, fly %2", [_flockA, _flockB] apply { _x get "level" }, [_flockA, _flockB] apply { (_x get "flight") isNotEqualTo [] }]] call _fnc_check;
{
    _x params ["_unit", "_name"];
    ([_unit] call _fnc_read) params [["_takeOffs", []], "", "", ["_shows", []], "", ["_isMoving", true], "", ["_left", -1]];
    private _flights = _takeOffs apply { [_x select 0, _x select 2] };
    private _back = _flights select { (_x select 1) in ["home", "arrive"] };
    _back sort true;
    private _expected = [[_nameA], [_nameB]];
    _expected sort true;
    ["B03", [_nameB, "retreat"] in _flights && { (_back apply { [_x select 0] }) isEqualTo _expected } && { count _flights isEqualTo 4 },
        format ["%1 was told of the retreat and of one way home per flock | %2", _name, _flights]] call _fnc_check;
    ["B03", _shows isEqualTo [] && { !_isMoving } && { _left isEqualTo 0 }, format ["%1 no bird and no handler left | shows %2, moving %3, birds left %4", _name, _shows apply { _x select 0 }, _isMoving, _left]] call _fnc_check;
    ([_unit] call _fnc_same) params ["_same", "_got", "_entries"];
    ["B03", _same, format ["%1 knows the same flocks as the server | %2 of %3", _name, _got, _entries]] call _fnc_check;
} forEach _clients;

// ---------------------------------------------------------------- B04: a storm drives them away, and they come back after it
// there is no retreat, so they leave. Not 3 km far, so the part doesn't take ten minutes
{ [_kinds get _x, "leavedistance", 700] call _fnc_set; [_kinds get _x, "arrivedistance", 600] call _fnc_set } forEach ["group", "pair"];
mptest_birdsFree = [];
storm_fx_avifauna_retreats = createHashMap;
call _fnc_start;
["mptest_storm_Birds", 0, 1] call storm_core_fnc_request;
[{ (call _fnc_flocks) findIf { (_x get "level") < 3 } < 0 }, 60] call _fnc_waitFor;
["B04", (call _fnc_flocks) findIf { (_x get "level") < 3 } < 0, format ["the storm drives every flock away | levels %1", (call _fnc_flocks) apply { _x get "level" }]] call _fnc_check;
uiSleep 5;
private _names = [_flockA, _flockB, _flockC] apply { _x call _fnc_name };
_names sort true;
{
    _x params ["_unit", "_name"];
    ([_unit] call _fnc_read) params [["_takeOffs", []], "", "", ["_shows", []]];
    private _told = _takeOffs apply { _x select 0 };
    _told sort true;
    ["B04", _told isEqualTo _names && { _takeOffs findIf { !((_x select 2) in ["retreat", "leave"]) } < 0 }, format ["%1 was told of one flight away per flock | %2", _name, _takeOffs apply { [_x select 0, _x select 2] }]] call _fnc_check;
    private _birds = 0;
    { _birds = _birds + (_x select 1) } forEach _shows;
    ["B04", count _shows isEqualTo 3 && { _birds > 0 }, format ["%1 shows the three flocks on their way | %2 flocks, %3 birds", _name, count _shows, _birds]] call _fnc_check;
} forEach _clients;

[0] call storm_core_fnc_stop;
[{ isNil "storm_core_state" }, 15] call _fnc_waitFor;
[_fnc_home, 300] call _fnc_waitFor;
uiSleep 5;
["B04", call _fnc_home && { (call _fnc_flocks) findIf { (_x get "position") isNotEqualTo (_x get "homePosition") } < 0 } && { count (call _fnc_flocks) isEqualTo 3 },
    format ["after the storm every flock is home again | %1 flocks, levels %2", count (call _fnc_flocks), (call _fnc_flocks) apply { _x get "level" }]] call _fnc_check;
{
    _x params ["_unit", "_name"];
    ([_unit] call _fnc_read) params [["_takeOffs", []], "", "", ["_shows", []], "", ["_isMoving", true], "", ["_left", -1]];
    // a flock that comes back from further away than the server tells of takes off untold, and is shown when it is near
    private _back = (_takeOffs select { (_x select 2) in ["home", "arrive"] }) apply { _x select 0 };
    ["B04", count _back isEqualTo count (_back arrayIntersect _back) && { count _takeOffs <= 6 }, format ["%1 was told of no flight twice | %2", _name, _takeOffs apply { [_x select 0, _x select 2] }]] call _fnc_check;
    ["B04", _shows isEqualTo [] && { !_isMoving } && { _left isEqualTo 0 }, format ["%1 no bird and no handler left | shows %2, moving %3, birds left %4", _name, _shows apply { _x select 0 }, _isMoving, _left]] call _fnc_check;
    ([_unit] call _fnc_same) params ["_same", "_got", "_entries"];
    ["B04", _same && { _got isEqualTo 3 }, format ["%1 knows the same flocks as the server | %2 of %3", _name, _got, _entries]] call _fnc_check;
} forEach _clients;

// ---------------------------------------------------------------- B05: what six flocks in the air cost
storm_fx_avifauna_set_airMax = 10;
private _more = [[60, 90], [180, 90], [300, 90]] apply { _x call _fnc_plant };
isNil { { ["group", _x select 0, _x select 1, true] call storm_fx_avifauna_fnc_addFlock } forEach _more };
[{ count (call _fnc_flocks) isEqualTo 6 && { (call _fnc_flocks) findIf { !(_x get "isPublic") } < 0 } }, 20] call _fnc_waitFor;
{ [_kinds get _x, "startlemin", 40] call _fnc_set; [_kinds get _x, "startlemax", 40] call _fnc_set } forEach ["group", "pair"];
uiSleep 3;

{ [_x select 0, "birds", ["frames"]] call _fnc_ask } forEach _clients;
private _serverBefore = diag_fps;
uiSleep 8;
private _before = _clients apply { ([_x select 0, "birds", ["frames"]] call _fnc_ask) param [0, 0] };

private _flights = [];
isNil { _flights = (call _fnc_flocks) apply { [_x, 1, _x get "position", false] call storm_fx_avifauna_fnc_takeOff } };
private _total = 0;
{ _total = _total + (_x get "count") } forEach (call _fnc_flocks);
["B05", _flights findIf { (_x param [0, ""]) isNotEqualTo "startle" } < 0, format ["six flocks are startled at once | %1, %2 birds", _flights apply { _x param [0, ""] }, _total]] call _fnc_check;
uiSleep 5;
{ [_x select 0, "birds", ["frames"]] call _fnc_ask } forEach _clients;
uiSleep 8;
private _during = _clients apply { ([_x select 0, "birds", ["frames"]] call _fnc_ask) param [0, 0] };
private _serverDuring = diag_fps;
{
    _x params ["_unit", "_name"];
    ([_unit] call _fnc_read) params ["", "", "", ["_shows", []]];
    private _birds = 0;
    { _birds = _birds + (_x select 1) } forEach _shows;
    ["B05", count _shows isEqualTo 6 && { _birds isEqualTo _total }, format ["%1 shows all of them | %2 flocks, %3 of %4 birds", _name, count _shows, _birds, _total]] call _fnc_check;
    private _fps = [_before select _forEachIndex, _during select _forEachIndex];
    ["B05", (_fps select 1) >= 0.7 * (_fps select 0), format ["%1 they cost less than three of ten frames | %2 fps before, %3 with %4 birds in the air", _name, _fps select 0, _fps select 1, _birds]] call _fnc_check;
} forEach _clients;
["B05", _serverDuring >= 0.7 * _serverBefore, format ["the server keeps its frames | %1 fps before, %2 with six flocks in the air", _serverBefore, _serverDuring]] call _fnc_check;
[{ (call _fnc_flocks) findIf { (_x get "flight") isNotEqualTo [] } < 0 }, 60] call _fnc_waitFor;
uiSleep 5;

// ---------------------------------------------------------------- B06: a player who joins while a flock flies
{ (_kinds get _x) set ["startlemin", LONG_FLIGHT]; (_kinds get _x) set ["startlemax", LONG_FLIGHT] } forEach ["group", "pair"];
private _flightLong = [];
isNil { _flightLong = [_flockA, 1, _flockA get "position", false] call storm_fx_avifauna_fnc_takeOff };
private _known = call _fnc_players;
private _player3 = objNull;
"START client6" call _fnc_runner;
[{ count (call _fnc_players) > count _known }, JOIN_TIMEOUT] call _fnc_waitFor;
_player3 = ((call _fnc_players) - _known) param [0, objNull];
["B06", !isNull _player3, format ["a third client joins | %1", _player3]] call _fnc_check;
if ( !isNull _player3 ) then {
    [_player3] call _fnc_clientUp;
    uiSleep 6;
    private _remaining = (_flightLong param [3, 0]) + (_flightLong param [4, 0]) - CBA_missionTime;
    ["B06", _remaining > 10 && { (_flockA get "flight") isEqualTo _flightLong }, format ["the flock still flies when the client is up | %1 s to go", _remaining]] call _fnc_check;
    ([_player3] call _fnc_read) params [["_takeOffs", []], "", ["_time", 0], ["_shows", []], "", ["_isMoving", false], ["_isStarted", false], "", ["_wrong", -1]];
    ((_shows select { (_x select 0) isEqualTo _nameA }) param [0, []]) params ["", ["_birds", 0], "", ["_middle", [0, 0, 0]], ["_mean", [0, 0, 0]]];
    private _expected = [_flockA get "position", _flightLong, _flockA get "seed", _time] call storm_fx_avifauna_fnc_getPosition;
    ["B06", _isStarted && { _takeOffs isEqualTo [] }, format ["its client part runs, and nobody told it of the take-off | runs %1, told of %2", _isStarted, count _takeOffs]] call _fnc_check;
    ["B06", _birds isEqualTo (_flockA get "count") && { _isMoving } && { _wrong isEqualTo 0 }, format ["it shows every bird of the flock | %1 of %2", _birds, _flockA get "count"]] call _fnc_check;
    ["B06", _middle distance _expected < 0.1 && { _mean distance _expected < 30 }, format ["in the same place as the server | %1 m apart, its birds %2 m around it", _middle distance _expected, _mean distance _expected]] call _fnc_check;
    ([_player3] call _fnc_same) params ["_same", "_got", "_entries"];
    ["B06", _same && { _got isEqualTo 6 }, format ["it knows the same flocks as the server | %1 of %2", _got, _entries]] call _fnc_check;
    _clients pushBack [_player3, "client 3"];
};

// ---------------------------------------------------------------- B07: nothing is left
[_player2, "birds", ["remove"]] call _fnc_ask;
[{ count (call _fnc_flocks) isEqualTo 0 }, 15] call _fnc_waitFor;
uiSleep 4;
["B07", count (call _fnc_flocks) isEqualTo 0 && { (call _fnc_entries) isEqualTo [] }, format ["client 2 removes all flocks at once | %1 flocks, the server tells of %2", count (call _fnc_flocks), count (call _fnc_entries)]] call _fnc_check;
["B07", allMissionObjects "storm_fx_avifauna_Helper" isEqualTo [], format ["no helper for Zeus is left | %1", count allMissionObjects "storm_fx_avifauna_Helper"]] call _fnc_check;
{
    _x params ["_unit", "_name"];
    ([_unit] call _fnc_read) params ["", ["_got", [0]], "", ["_shows", [0]], "", ["_isMoving", true], "", ["_left", -1]];
    ["B07", _got isEqualTo [] && { _shows isEqualTo [] } && { !_isMoving } && { _left isEqualTo 0 },
        format ["%1 no flock, no bird and no handler left | flocks %2, shows %3, moving %4, birds left %5", _name, count _got, count _shows, _isMoving, _left]] call _fnc_check;
} forEach _clients;
if ( !isNull _player3 ) then { "STOP client6" call _fnc_runner };

// the server as it was
reverse _saved;
{ _x params ["_map", "_key", "_value"]; _map set [_key, _value] } forEach _saved;
storm_fx_avifauna_definition set ["findPlants", _find];
if ( isNil "_airMax" ) then { storm_fx_avifauna_set_airMax = nil } else { storm_fx_avifauna_set_airMax = _airMax };
storm_fx_avifauna_cells = createHashMap;
storm_fx_avifauna_retreats = createHashMap;
mptest_birdsFree = nil;
{ deleteVehicle _x } forEach _objects;
"BIRDS checked" call _fnc_runner;
