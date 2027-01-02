/*
* Author: Zorn
* The placement part of the scenario (dedicated server, scheduled): every client has the same list of places, one that joins late
* gets it too, and one that joins after the end gets nothing. With a type of its own (mptest_fnc_placementType), without a storm.
* On a terrain with trees (-World Stratis) also with leaves on three of its trees: do the references to them arrive, also late?
* And with the fires of fx_fires, large ones on the ground, so they work on every terrain. And with the streamers of fx_blowing: the same
* spots for everyone, and the same moment of a burst. They are only drawn on the clients, so the time of the mission has to be the same.
* The same for the plumes, where the kind of each cloud also has to be the same. Both have a steady wind: when it turns, the server drops all
* spots, and then no burst can be compared. Without a storm, ACE would turn it as it likes.
* And the server forces the two settings of the particles: that has to reach a client that is there, and one that joins late.
* Each time a client asks for the whole lists, the server writes a line to the log (initServer.sqf).
* No player may die: mptest_fnc_protectPlayer runs on every client from the moment it joins.
* Only with the word "placement" in the options of tools\mptest-local.ps1. Meant for a short round of its own, together with "only":
* it starts client 2 and client 3.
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
* call mptest_fnc_scenarioPlacement;
*
* Public: No
*/

#define JOIN_TIMEOUT 180
#define TYPE "mptest_places"
#define TREES 3
// fires for a group of players
#define FIRES 4
// spots of streamers that have to be there at least. One group gets 12
#define STREAMERS 6
// the same for the plumes. One group gets 16
#define PLUMES 8
// the two settings of the particles, and what the server forces: [setting, own value of client 1, forced, default]
#define SETTINGS [["storm_core_particle_set_amount", 0.5, 1, 1], ["storm_core_particle_set_adaptive", true, false, true]]
// seconds that a client may be late with a burst: it looks every 0.2 s, and a frame can be long
#define BURST_LATE 0.5
// seconds that the clock of a client may be off, with the way of the answer
#define CLOCK_OFF 1
// The steady wind for the streamers and the plumes: m/s, and degrees where it blows to
#define WIND_SPEED 8
#define WIND_DIRECTION 90
// Seconds until it has to be there. From a calm start the game can take half a minute
#define WIND_TIMEOUT 60
// degrees that it may be off: a gust of the game can be on top
#define WIND_OFF 5
// The server drops a spot when the wind has turned by more degrees than this: TURN_MAX of fx_blowing
#define WIND_TURN 15
// metres around the site for the trees and for the players. Together below the 400 m in which a client shows leaves
#define TREE_RADIUS 150
#define SPOT_RADIUS 100
// how far away a place with trees may be
#define SEARCH_RADIUS 2000

private _fnc_join = {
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

// the player can't be hurt, stands on land and hasn't died
private _fnc_checkSafe = {
    params ["_unit", "_name"];
    (([_unit, "placement"] call _fnc_ask) param [6, []]) params [["_canBeHurt", true], ["_isOverWater", true], ["_deaths", -1]];
    ["N05", alive _unit && { !_canBeHurt } && { !_isOverWater } && { _deaths isEqualTo 0 },
        format ["%1 is safe | can be hurt %2, over water %3, deaths %4, at %5", _name, _canBeHurt, _isOverWater, _deaths, (getPosATL _unit) apply { round _x }]] call _fnc_check;
};

private _fnc_revision = { storm_core_placement_revisions getOrDefault [TYPE, 0] };
private _fnc_sent = { (storm_core_placement_server getOrDefault [TYPE, createHashMap]) getOrDefault ["sent", []] };

// the list of a client against the one that the server sent
private _fnc_compare = {
    params ["_unit", "_test", "_name"];
    private _sent = call _fnc_sent;
    ([_unit, "placement"] call _fnc_ask) params [["_runs", false], ["_list", []], ["_shown", -1], "", ["_change", -1]];
    private _isSame = count _list isEqualTo count _sent && {
        _sent findIf {
            (_list select (_sent find _x)) params ["_position", "_data"];
            _position vectorDistance (_x select 0) > 0.1 || { _data isNotEqualTo (_x select 1) }
        } isEqualTo -1
    };
    [_test, _isSame && { _sent isNotEqualTo [] }, format ["%1 has the list of the server | %2 of %3 places", _name, count _list, count _sent]] call _fnc_check;
    [_test, _change isEqualTo call _fnc_revision, format ["%1 has got every change | %2 of %3", _name, _change, call _fnc_revision]] call _fnc_check;
    [_test, _runs && { _shown isEqualTo count _sent }, format ["%1 shows all of them | %2, loop %3", _name, _shown, _runs]] call _fnc_check;
};

private _fnc_checkNothing = {
    params ["_unit", "_test", "_name", ["_neverShown", false]];
    ([_unit, "placement"] call _fnc_ask) params [["_runs", true], ["_list", [0]], ["_shown", -1], ["_shows", -1], ["_change", -1]];
    [_test, !_runs && { _list isEqualTo [] } && { _shown isEqualTo 0 }, format ["%1 has no places | loop %2, list %3, shown %4", _name, _runs, _list, _shown]] call _fnc_check;
    if ( _neverShown ) then {
        // the number of the last change came with the empty list, so the server has answered
        [_test, _shows isEqualTo 0 && { _change isEqualTo call _fnc_revision }, format ["%1 never got any, and knows that there is none | shown so far %2, change %3 of %4", _name, _shows, _change, call _fnc_revision]] call _fnc_check;
    };
};

// brings a player to the trees, if the start is too far away
private _fnc_toTrees = {
    params ["_unit"];
    if ( _unit distance2D _site <= SPOT_RADIUS ) exitWith {};
    private _spot = [_site, SPOT_RADIUS] call mptest_fnc_findSpot;
    if ( _spot isEqualTo [] ) exitWith { ["N04", false, "no safe place near the trees |"] call _fnc_check };
    _unit setPosATL _spot;
    // the client loop runs every second
    uiSleep 4;
};

// the trees of a client against those that the server sent
private _fnc_compareTrees = {
    params ["_unit", "_name"];
    private _sent = ((storm_core_placement_server getOrDefault ["leafabscission", createHashMap]) getOrDefault ["sent", []]) apply { getPosWorld (_x select 0) };
    private _distance = round (_unit distance2D _site);
    (([_unit, "placement"] call _fnc_ask) param [5, []]) params [["_runs", false], ["_got", []]];
    private _nulls = { _x select 0 } count _got;
    private _isSame = count _got isEqualTo count _sent && { _sent findIf { _x vectorDistance (_got select (_sent find _x) select 1) > 0.1 } isEqualTo -1 };
    ["N04", count _got isEqualTo TREES && { _nulls isEqualTo 0 }, format ["%1 knows the trees | %2 of %3, null: %4, %5 m away", _name, count _got, TREES, _nulls, _distance]] call _fnc_check;
    ["N04", _isSame, format ["%1 the same trees as on the server | %2, server %3", _name, _got apply { _x select 1 }, _sent]] call _fnc_check;
    ["N04", _runs && { (_got apply { _x select 2 }) isEqualTo [1, 1, 1] }, format ["%1 one particle source for each tree | %2", _name, _got apply { _x select 2 }]] call _fnc_check;
};

private _fnc_checkNoLeafabscission = {
    params ["_unit", "_name"];
    (([_unit, "placement"] call _fnc_ask) param [5, []]) params [["_runs", true], ["_got", [0]], ["_sources", -1]];
    ["N04", !_runs && { _got isEqualTo [] } && { _sources isEqualTo 0 },
        format ["%1 has no leaves | loop %2, list %3, particle sources %4", _name, _runs, _got, _sources]] call _fnc_check;
};

private _fnc_sentFires = { (storm_core_placement_server getOrDefault ["fires", createHashMap]) getOrDefault ["sent", []] };

// The fires of a client against those that the server sent. The server lights one every 2 seconds, and a group that moves gets others:
// so it waits until there are enough, and asks again while the list is changing
private _fnc_compareFires = {
    params ["_unit", "_name"];
    private _sent = [];
    private _list = [];
    private _shown = -1;
    private _isSame = [{
        _sent = +(call _fnc_sentFires);
        (([_unit, "placement"] call _fnc_ask) param [7, []]) params [["_runs", false], ["_got", []], ["_count", -1]];
        _list = _got;
        _shown = _count;
        _runs && { count _sent >= FIRES } && { count _list isEqualTo count _sent } && { _shown isEqualTo count _sent } && {
            _sent findIf {
                (_list select (_sent find _x)) params ["_position", "_kind"];
                _position vectorDistance (_x select 0) > 0.1 || { _kind isNotEqualTo (_x select 1) }
            } isEqualTo -1
        }
    }, 40] call _fnc_waitFor;
    ["N06", _isSame, format ["%1 has and shows the fires of the server | list %2, shown %3, server %4", _name, count _list, _shown, count _sent]] call _fnc_check;
};

private _fnc_checkNoFires = {
    params ["_unit", "_name"];
    private _state = [];
    // the lights fade for 6 seconds
    private _isGone = [{
        _state = ([_unit, "placement"] call _fnc_ask) param [7, []];
        _state isEqualTo [false, [], 0, 0]
    }, 15] call _fnc_waitFor;
    ["N06", _isGone, format ["%1 has no fires | loop, list, shown, lights: %2", _name, _state]] call _fnc_check;
};

// The streamers and the plumes: [type, test, place in the answer of mptest_fnc_placementClient, spots that have to be there at least]
private _streamers = ["streamers", "N07", 8, STREAMERS];
private _plumes = ["plumes", "N08", 9, PLUMES];
private _fnc_sentSpots = {
    params ["_type"];
    (storm_core_placement_server getOrDefault [_type, createHashMap]) getOrDefault ["sent", []]
};

// two entries of a list: places within 0.1 m, other vectors and numbers nearly the same, and texts exactly (preset and kind of cloud)
private _fnc_isSameSpot = {
    params ["_first", "_second"];
    if ( count _first isNotEqualTo count _second ) exitWith { false };
    private _isSame = true;
    {
        private _other = _second select _forEachIndex;
        private _fits = switch ( true ) do {
            case !( _x isEqualType _other ): { false };
            case ( _x isEqualType [] ): { _x vectorDistance _other < ([0.01, 0.1] select (_forEachIndex isEqualTo 0)) };
            case ( _x isEqualType 0 ): { abs (_x - _other) < 0.01 };
            default { _x isEqualTo _other };
        };
        if ( !_fits ) then { _isSame = false };
    } forEach _first;
    _isSame
};

// The spots of a client against those that the server sent. They change every few seconds, so it asks again until nothing came in between
private _fnc_compareSpots = {
    params ["_unit", "_name", "_what"];
    _what params ["_type", "_test", "_index", "_least"];
    private _sent = [];
    private _list = [];
    private _isSame = [{
        _sent = +([_type] call _fnc_sentSpots);
        (([_unit, "placement"] call _fnc_ask) param [_index, []]) params [["_runs", false], ["_got", []]];
        _list = _got;
        _runs && { count _sent >= _least } && { count _list isEqualTo count _sent } && {
            _sent findIf { !([_x, _list select (_sent find _x)] call _fnc_isSameSpot) } isEqualTo -1
        }
    }, 40] call _fnc_waitFor;
    [_test, _isSame, format ["%1 has the %2 of the server | list %3, server %4", _name, _type, count _list, count _sent]] call _fnc_check;
};

private _fnc_windText = { format ["%1 m/s to %2 degrees", (vectorMagnitude wind) toFixed 1, windDir toFixed 1] };

// Counts why the server drops spots, until the handler is removed. It looks in every frame, because later the wind can be back where it was.
// The same order as in storm_core_placement_fnc_selectPlaces. Arguments: type, entries of "active" to watch, reasons
private _fnc_watchSpots = {
    params ["_arguments"];
    _arguments params ["_type", "_watched", "_reasons"];
    private _places = ((storm_core_placement_server getOrDefault [_type, createHashMap]) getOrDefault ["active", []]) apply { _x select 0 };
    private _gone = _watched select { !((_x select 0) in _places) };
    if ( _gone isEqualTo [] ) exitWith {};
    _arguments set [1, _watched select { (_x select 0) in _places }];

    private _targets = [] call storm_core_placement_fnc_getTargets;
    private _request = [_targets] call (storm_core_placement_types get _type get "getRequest");
    private _leadTime = _request getOrDefault ["leadTime", 0];
    private _positions = _targets apply { (getPosATL _x) vectorAdd ((velocity vehicle _x) vectorMultiply _leadTime) };
    {
        _x params ["_place", "_data", "_timeEnd"];
        private _turn = abs (windDir - (_data select 1));
        private _reason = switch ( true ) do {
            case ( CBA_missionTime >= _timeEnd ): { "time" };
            case ( (_turn min (360 - _turn)) > WIND_TURN ): { "wind" };
            case ( _positions findIf { _x distance2D _place <= (_request getOrDefault ["radius", 0]) } < 0 ): { "players" };
            default { "other" };
        };
        _reasons set [_reason, (_reasons getOrDefault [_reason, 0]) + 1];
    } forEach _gone;
};

// Every burst of a client has to start when the function of the mod says for its spot, and the clock has to be that of the server. So two
// clients blow at the same moment, and nobody has to send it
private _fnc_checkBursts = {
    params ["_unit", "_name", "_what"];
    _what params ["_type", "_test", "", "_least"];
    private _spots = createHashMap;
    { _spots set [[_x select 0] call storm_core_placement_fnc_getKey, _x] } forEach ([_type] call _fnc_sentSpots);
    private _windText = call _fnc_windText;
    private _reasons = createHashMap;
    private _active = +((storm_core_placement_server getOrDefault [_type, createHashMap]) getOrDefault ["active", []]);
    private _handle = [_fnc_watchSpots, 0, [_type, _active, _reasons]] call CBA_fnc_addPerFrameHandler;
    ([_unit, "bursts", [14, _type], 40] call _fnc_ask) params [["_bursts", []], ["_clock", -1]];
    [_handle] call CBA_fnc_removePerFrameHandler;
    // how far the clock of the client is behind, including the way of the answer
    private _behind = CBA_missionTime - _clock;
    [_test, abs _behind < CLOCK_OFF, format ["%1 has the time of the server | %2 s behind", _name, _behind]] call _fnc_check;

    // why bursts can be at unknown spots: the server has dropped the old ones, for example because the wind has turned
    private _now = ([_type] call _fnc_sentSpots) apply { [_x select 0] call storm_core_placement_fnc_getKey };
    [_test, "INFO", format ["2P %1: the %2 while watching | wind %3 before, %4 after, %5 of %6 spots are still there, %7 in the list now. Gone: %8 wind has turned, %9 time over, %10 no player near, %11 other",
        _name, _type, _windText, call _fnc_windText, { _x in _spots } count _now, count _spots, count _now,
        _reasons getOrDefault ["wind", 0], _reasons getOrDefault ["time", 0], _reasons getOrDefault ["players", 0], _reasons getOrDefault ["other", 0]]] call mptest_fnc_log;

    private _wrong = [];
    private _known = 0;
    {
        _x params ["_key", "_number", "_time"];
        private _spot = _spots getOrDefault [_key, []];
        if ( _spot isEqualTo [] ) then { continue };
        _known = _known + 1;
        // now the burst blows, and a bit before it didn't
        private _blows = ([_spot, _time] call storm_fx_blowing_fnc_getBurst) isEqualTo _number;
        private _isNew = ([_spot, _time - BURST_LATE] call storm_fx_blowing_fnc_getBurst) isNotEqualTo _number;
        if ( !_blows || { !_isNew } ) then { _wrong pushBack _x };
    } forEach _bursts;
    [_test, _known >= _least && { _wrong isEqualTo [] }, format ["%1: the bursts of the %2 start on time | %3 of %4 at known spots, wrong: %5", _name, _type, _known, count _bursts, _wrong]] call _fnc_check;
};

private _fnc_checkNoSpots = {
    params ["_unit", "_name"];
    {
        _x params ["_type", "_test", "_index"];
        private _state = [];
        private _isGone = [{
            _state = ([_unit, "placement"] call _fnc_ask) param [_index, []];
            _state isEqualTo [false, [], 0]
        }, 10] call _fnc_waitFor;
        [_test, _isGone, format ["%1 has no %2 | loop, list, shown: %3", _name, _type, _state]] call _fnc_check;
    } forEach [_streamers, _plumes];
};

// the settings of the particles on a client. _own: the player sets the own values first, and the forced ones have to stay
private _fnc_checkSettings = {
    params ["_unit", "_name", "_expected", ["_own", []]];
    private _got = [_unit, "particleSettings", _own] call _fnc_ask;
    ["N09", _got isEqualTo _expected, format ["%1: amount and adaptive | %2, expected %3", _name, _got, _expected]] call _fnc_check;
};

// ---------------------------------------------------------------- leaves on trees of the terrain, before client 2 joins
[_player1, "client 1"] call _fnc_checkSafe;
private _start = getPosATL _player1;
private _site = _start;
private _trees = ([_site, TREE_RADIUS, TREES] call storm_fx_leafabscission_fnc_findTrees) apply { _x select 0 };
if ( count _trees < TREES ) then {
    // not enough near the start: around a tree further away, with a safe place for the players
    {
        private _place = getPosATL (_x select 0);
        _trees = ([_place, TREE_RADIUS, TREES] call storm_fx_leafabscission_fnc_findTrees) apply { _x select 0 };
        if ( count _trees isEqualTo TREES && { ([_place, SPOT_RADIUS] call mptest_fnc_findSpot) isNotEqualTo [] } ) exitWith { _site = _place };
        _trees = [];
    } forEach ([_start, SEARCH_RADIUS, 10] call storm_fx_leafabscission_fnc_findTrees);
};
private _hasTrees = count _trees isEqualTo TREES;
if ( _hasTrees ) then {
    ["N04", "INFO", format ["2P trees | on %1, %2 m from the start", worldName, round (_start distance2D _site)]] call mptest_fnc_log;
    [_player1] call _fnc_toTrees;
    { [_x, "storm_fx_leafabscission_Wind", 1] call storm_fx_leafabscission_fnc_addTree } forEach _trees;
} else {
    ["N04", "INFO", format ["2P skipped | %1 has no safe place with %2 trees within %3 m", worldName, TREES, SEARCH_RADIUS]] call mptest_fnc_log;
};

// ---------------------------------------------------------------- client 1 is there from the start
mptest_placementCount = 6;
[TYPE] call storm_core_placement_fnc_startLoop;
uiSleep 4;
["N01", count (call _fnc_sent) isEqualTo 6, format ["the server finds places around the player | %1 of 6", count (call _fnc_sent)]] call _fnc_check;
[_player1, "N01", "client 1"] call _fnc_compare;
if ( _hasTrees ) then { [_player1, "client 1"] call _fnc_compareTrees };

// without a storm: only large fires, which need no grass and no plants, and they burn until the end of this part
private _values = ["storm_fx_fires_Firestorm"] call storm_fx_fires_fnc_getValues;
{ _values set _x } forEach [["maxfires", FIRES], ["plantshare", 0], ["largeshare", 1], ["lifemin", 3600], ["lifemax", 3600]];
storm_fx_fires_slots = createHashMapFromArray [["mptest_fires", ["storm_fx_fires_Firestorm", _values, 1]]];
["fires"] call storm_core_placement_fnc_startLoop;
[_player1, "client 1"] call _fnc_compareFires;

// The server searches, so it has to see roofs and walls although nobody looks at them from there
private _shed = createVehicle ["Land_i_House_Small_01_V1_F", _start vectorAdd [0, 150, 0], [], 0, "CAN_COLLIDE"];
uiSleep 1;
private _shedPlace = getPosASL _shed;
private _roof = lineIntersectsSurfaces [_shedPlace vectorAdd [0, 0, 0.5], _shedPlace vectorAdd [0, 0, 20]];
["N07", _roof isNotEqualTo [], format ["a dedicated server sees the roof of a house | %1 surfaces", count _roof]] call _fnc_check;
deleteVehicle _shed;

// A steady wind until the end of this part. ACE only moves the wind on the server, and only the server reads this variable
private _aceBefore = missionNamespace getVariable ["ace_weather_disableWindSimulation", false];
private _windBefore = wind;
private _fnc_freeWind = {
    // unlocked, and ACE goes on with its own, as after a storm (storm_fx_wind_fnc_remove)
    setWind [_windBefore select 0, _windBefore select 1, false];
    ace_weather_disableWindSimulation = _aceBefore;
};
private _windTextBefore = call _fnc_windText;
ace_weather_disableWindSimulation = true;
setWind [WIND_SPEED * sin WIND_DIRECTION, WIND_SPEED * cos WIND_DIRECTION, true];
private _windStart = diag_tickTime;
private _isSteady = [{
    private _turn = abs (windDir - WIND_DIRECTION);
    vectorMagnitude wind > 0.8 * WIND_SPEED && { (_turn min (360 - _turn)) < WIND_OFF }
}, WIND_TIMEOUT] call _fnc_waitFor;
["N07", _isSteady, format ["steady wind on the server | %1 after %2 s, %3 before, ACE's wind was paused before: %4",
    call _fnc_windText, (diag_tickTime - _windStart) toFixed 1, _windTextBefore, _aceBefore]] call _fnc_check;

// also without a storm. The spots come and go as in one, so the list also changes while client 2 joins
private _blowing = ["storm_fx_blowing_SandStreamers", "storm_fx_blowing_SandPlumes"] apply { +([_x] call storm_fx_blowing_fnc_getValues) };
storm_fx_blowing_slots = createHashMapFromArray [
    ["mptest_streamers", ["storm_fx_blowing_SandStreamers", _blowing select 0, 1]],
    ["mptest_plumes", ["storm_fx_blowing_SandPlumes", _blowing select 1, 1]]
];
{ [_x] call storm_core_placement_fnc_startLoop } forEach ["streamers", "plumes"];
{ [_player1, "client 1", _x] call _fnc_compareSpots } forEach [_streamers, _plumes];

// The server forces the settings of the particles, like for a PvP. Before client 2 joins
private _ownValues = SETTINGS apply { [_x select 0, _x select 1] };
private _forcedValues = SETTINGS apply { _x select 2 };
[_player1, "client 1 with its own values", SETTINGS apply { _x select 1 }, _ownValues] call _fnc_checkSettings;
{ [_x select 0, _x select 2, 1, "server"] call CBA_settings_fnc_set } forEach SETTINGS;
uiSleep 2;
[_player1, "client 1, forced by the server", _forcedValues] call _fnc_checkSettings;
[_player1, "client 1 tries to change them", _forcedValues, _ownValues] call _fnc_checkSettings;
private _fnc_freeSettings = { { [_x select 0, _x select 3, 0, "server"] call CBA_settings_fnc_set } forEach SETTINGS };

// ---------------------------------------------------------------- client 2 joins late
private _player2 = [2, "N02"] call _fnc_join;
if ( isNull _player2 ) exitWith {
    mptest_placementCount = 0;
    call _fnc_freeSettings;
    ["mptest_fires"] call storm_fx_fires_fnc_remove;
    { [_x] call storm_fx_blowing_fnc_remove } forEach ["mptest_streamers", "mptest_plumes"];
    call _fnc_freeWind;
    { [_x] call storm_fx_leafabscission_fnc_removeTree } forEach _trees;
};
[_player2, "client 2"] call _fnc_checkSafe;
[_player2, "N02", "client 2, a late joiner"] call _fnc_compare;
if ( _hasTrees ) then {
    [_player2] call _fnc_toTrees;
    [_player2, "client 2, a late joiner"] call _fnc_compareTrees;
};
[_player2, "client 2, a late joiner"] call _fnc_compareFires;
[_player1, "client 1, after client 2 has joined"] call _fnc_compareFires;
{
    [_player2, "client 2, a late joiner", _x] call _fnc_compareSpots;
    [_player1, "client 1, after client 2 has joined", _x] call _fnc_compareSpots;
} forEach [_streamers, _plumes];
// for the bursts the spots have to stay longer than it takes to watch them. The old ones are gone after 16 s
{ _x set ["lifemin", 600]; _x set ["lifemax", 600] } forEach _blowing;
uiSleep 20;
{
    [_player2, "client 2, a late joiner", _x] call _fnc_checkBursts;
    [_player1, "client 1", _x] call _fnc_checkBursts;
} forEach [_streamers, _plumes];

[_player2, "client 2, a late joiner", _forcedValues] call _fnc_checkSettings;
call _fnc_freeSettings;
uiSleep 2;
[_player1, "client 1 is free again", SETTINGS apply { _x select 1 }] call _fnc_checkSettings;
[_player1, "client 1 with the default values", SETTINGS apply { _x select 3 }, SETTINGS apply { [_x select 0, _x select 3] }] call _fnc_checkSettings;

// ---------------------------------------------------------------- the list changes while both are there
private _before = +(call _fnc_sent);
mptest_placementCount = 10;
private _changed = [{ (call _fnc_sent) isNotEqualTo _before }, 10] call _fnc_waitFor;
["N01", _changed, format ["the list changes | %1 places before, %2 now", count _before, count (call _fnc_sent)]] call _fnc_check;
uiSleep 3;
[_player1, "N01", "client 1 after a change"] call _fnc_compare;
[_player2, "N01", "client 2 after a change"] call _fnc_compare;

// many changes one right after the other: each one only says what is new and what is gone
for "_i" from 1 to 30 do {
    mptest_placementCount = 2 + floor random 15;
    [TYPE] call storm_core_placement_fnc_serverTick;
};
mptest_placementCount = 8;
[TYPE] call storm_core_placement_fnc_serverTick;
uiSleep 3;
[_player1, "N01", "client 1 after many changes"] call _fnc_compare;
[_player2, "N01", "client 2 after many changes"] call _fnc_compare;

// ---------------------------------------------------------------- the end
mptest_placementCount = 0;
["mptest_fires"] call storm_fx_fires_fnc_remove;
{ [_x] call storm_fx_blowing_fnc_remove } forEach ["mptest_streamers", "mptest_plumes"];
call _fnc_freeWind;
{ [_x] call storm_fx_leafabscission_fnc_removeTree } forEach _trees;
private _ended = [{ [TYPE, "leafabscission", "fires", "streamers", "plumes"] findIf { _x in storm_core_placement_server } isEqualTo -1 }, 10] call _fnc_waitFor;
["N03", _ended, format ["the loops of the server end | %1, left: %2", _ended, keys storm_core_placement_server]] call _fnc_check;
uiSleep 3;
(call mptest_fnc_placementClient) params ["_runs", "", "", "_shows"];
["N03", !_runs && { _shows isEqualTo 0 }, format ["a dedicated server never shows places | loop %1, shown so far %2", _runs, _shows]] call _fnc_check;
[_player1, "N03", "client 1"] call _fnc_checkNothing;
[_player2, "N03", "client 2"] call _fnc_checkNothing;
if ( _hasTrees ) then {
    [_player1, "client 1"] call _fnc_checkNoLeafabscission;
    [_player2, "client 2"] call _fnc_checkNoLeafabscission;
};
[_player1, "client 1"] call _fnc_checkNoFires;
[_player2, "client 2"] call _fnc_checkNoFires;
[_player1, "client 1"] call _fnc_checkNoSpots;
[_player2, "client 2"] call _fnc_checkNoSpots;

// ---------------------------------------------------------------- client 3 joins after the end, client 2 makes room for it
[_player2, "client 2 at the end"] call _fnc_checkSafe;
private _count = count (call _fnc_players);
"STOP client2" call _fnc_runner;
[{ count (call _fnc_players) < _count }, 60] call _fnc_waitFor;
private _player3 = [3, "N03"] call _fnc_join;
[_player1, "client 1 at the end"] call _fnc_checkSafe;
if ( isNull _player3 ) exitWith {};
[_player3, "N03", "client 3, joined after the end", true] call _fnc_checkNothing;
if ( _hasTrees ) then { [_player3, "client 3, joined after the end"] call _fnc_checkNoLeafabscission };
[_player3, "client 3, joined after the end"] call _fnc_checkNoFires;
[_player3, "client 3, joined after the end"] call _fnc_checkNoSpots;
[_player3, "client 3"] call _fnc_checkSafe;
