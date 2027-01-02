#include "..\script_component.hpp"

// Flocks a group of players gets, or loses because it has too many, in one run
#define STEP_MAX 1
// A flock keeps its plant for this long in the eyes of storm_core_placement_fnc_selectPlaces: for good. The id is added, so
// of two flocks always the same one goes first when a group has too many
#define NEVER 1e6

/*
* Author: Zorn
* Server, every SERVER_TICK seconds: keeps the flocks around the players. Every group of players wants a number of flocks
* of each kind near it. What is missing gets a plant, and a flock that no player is near is only remembered: the other machines
* don't know it any more, and after some time it is forgotten.
*
* Notes:
* - While the birds are off and no flock is left, a run ends at its first lines.
* - storm_core_placement_fnc_selectPlaces decides which flocks have a player near them and where one is missing. The flocks
*   themselves are the only record.
* - "Flocks at most" is the limit of the whole map. If the groups of players together want more, each gets its share.
* - Turned off while a mission runs: the flocks go one after the other.
* - It also ends the flights, lets a flock that fled come back when its home is calm again, and looks for vehicles and aircraft
*   near the flocks that a player is near.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_fx_avifauna_fnc_serverTick
*
* Public: No
*/

private _values = [] call FUNC(getValues);
private _mode = _values get "mode";
private _record = GVAR(record);
if ( _mode isEqualTo MODE_OFF && { count _record isEqualTo 0 } ) exitWith {};

private _config = [] call FUNC(getConfig);
private _time = CBA_missionTime;

// the first time the birds are on: the namespace with the flocks, which every machine gets by itself, also one that joins later
if ( isNil QGVAR(flocks) ) then {
    GVAR(flocks) = [true] call CBA_fnc_createNamespace;
    publicVariable QGVAR(flocks);
    [QGVAR(start), [], QGVAR(start)] call CBA_fnc_globalEventJIP;
};

private _rate = [] call FUNC(getRate);
if ( _rate isNotEqualTo GETMGVAR(rate,-1) ) then {
    GVAR(rate) = _rate;
    publicVariable QGVAR(rate);
};

private _sensitivity = _values get "sensitivity";
if ( _sensitivity isNotEqualTo GETMGVAR(sensitivity,-1) ) then {
    GVAR(sensitivity) = _sensitivity;
    publicVariable QGVAR(sensitivity);
};

// what the flocks do by themselves
private _calm = _config get "calm";
{
    private _flock = _y;
    private _flight = _flock get "flight";

    if ( _flight isNotEqualTo [] ) then {
        if ( _time >= (_flight select 3) + (_flight select 4) ) then { [_flock] call FUNC(land) };
        continue
    };

    if ( (_flock get "mood") isEqualTo "uneasy" && { _time >= _flock get "timeMood" } ) then {
        _flock set ["mood", "calm"];
        if ( _flock get "isPublic" ) then { [_flock] call FUNC(publish) };
    };

    // a vehicle or an aircraft next to a flock that a player is near
    if ( _flock get "isPublic" ) then {
        private _traffic = [_flock get "position"] call FUNC(getTraffic);
        if ( _traffic isNotEqualTo [] ) then {
            _traffic params ["_cause", "_source", "_points"];
            [_flock, _points, _source, _cause] call FUNC(frighten);
        };
    };
    if ( (_flock get "flight") isNotEqualTo [] ) then { continue };

    // away from home: back when its home is calm again, and it is calm itself
    if (
        (_flock get "level") > 0
        && { ([_flock get "homePosition", _flock get "fright", _time] call FUNC(getFright)) < _calm }
    ) then {
        [_flock, 0, _flock get "position", false] call FUNC(takeOff);
    };
} forEach _record;

// flocks of each kind for a group of 4 or more players
([_mode] call FUNC(getTerrain)) params ["_terrainAmount", "_pairShare"];
private _total = [0, (_config get "flocks") * _terrainAmount * (_values get "amount")] select (_mode isNotEqualTo MODE_OFF);
private _wanted = createHashMapFromArray [["group", _total * (1 - _pairShare)], ["pair", _total * _pairShare]];

private _kinds = _config get "kinds";
private _targets = [] call EFUNC(core_placement,getTargets);

// the limit of the map: if the groups of players together want more than that, each gets its share
private _sum = 0;
{
    private _size = count (_x select 1);
    {
        _sum = _sum + round (_y * linearConversion [1, 4, _size, _kinds get _x get "loneshare", 1, true]);
    } forEach _wanted;
} forEach ([_targets, _config get "groupradius"] call EFUNC(core_placement,groupTargets));
private _flocksMax = round GETMGVAR(set_flocksMax,12);
private _share = [1, _flocksMax / (_sum max 1)] select (_sum > _flocksMax);

// ids of the flocks that a player is near
private _present = [];
{
    private _kind = _x;
    private _request = createHashMapFromArray [
        ["count",       _y * _share],
        ["loneShare",   _kinds get _kind get "loneshare"],
        ["stepMax",     STEP_MAX],
        ["radius",      _config get "radius"],
        ["groupRadius", _config get "groupradius"],
        ["distanceMin", _config get "distancemin"],
        ["lifeMin",     0],
        ["lifeMax",     0],
        ["margin",      _config get "margin"],
        ["leadTime",    _config get "leadtime"],
        ["kind",        _kind]
    ];

    private _active = [];
    {
        if ( (_y get "kind") isEqualTo _kind && { !(_y get "isFixed") } ) then { _active pushBack [_y get "home", _x, NEVER + _x] };
    } forEach _record;

    {
        _x params ["_plant", "_data"];
        // a flock that is there already has its id here, a new plant where the birds would sit
        if ( _data isEqualType 0 ) then {
            _present pushBack _data;
        } else {
            // no new flock where it isn't calm
            if ( count _present < _flocksMax && { ([_data select 0] call FUNC(getFright)) < _calm } ) then {
                _present pushBack (([_kind, _plant, _data] call FUNC(addFlock)) get "id");
            };
        };
    } forEach ([_targets, _request, _active, GVAR(definition), _time] call EFUNC(core_placement,selectPlaces));
} forEach _wanted;

{
    private _flock = _record get _x;
    // a flock that left the area is only remembered
    private _isGone = (_flock get "level") isEqualTo 4 && { (_flock get "flight") isEqualTo [] };
    if ( !_isGone && { _x in _present || { _flock get "isFixed" } } ) then {
        _flock set ["timeNear", _time];
        if ( !(_flock get "isPublic") && { !(_flock get "isHidden") } ) then { [_flock] call FUNC(publish) };
    } else {
        [_flock, false] call FUNC(publish);

        // forgotten: the birds are off, or nobody was near for long. One that fled is remembered until it is home again, and one
        // that a module or a script has set until its plant is gone
        private _home = _flock get "home";
        private _isForgotten = !(_flock get "isFixed") && {
            _mode isEqualTo MODE_OFF
            || { (_flock get "level") isEqualTo 0 && { _time - (_flock get "timeNear") > _config get "memory" } }
        };
        if ( _isForgotten || { _home isEqualType objNull && { isNull _home || { damage _home >= 1 } } } ) then {
            _record deleteAt _x;
        };
    };
} forEach keys _record;
