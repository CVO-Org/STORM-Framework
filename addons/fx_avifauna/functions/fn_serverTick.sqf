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
*   themselves are the only record. A flock that is only remembered gets its plant back before a new flock gets another one.
* - "Flocks at most" is the limit of the whole map. If the groups of players together want more, each gets its share.
* - Turned off while a mission runs: the flocks go one after the other.
* - It also ends the flights, lets a flock that fled come back when its home is calm again, looks for vehicles and aircraft
*   near the flocks that a player is near, sends the flocks away that a storm is too strong for, and lets a calm flock move
*   to another plant now and then.
* - No new flock in a zone without birds, see storm_fx_avifauna_fnc_isBlocked. A flock that flies away for good is deleted
*   when it is gone, see storm_fx_avifauna_fnc_deleteFlock.
* - It keeps the helper objects for Zeus, see storm_fx_avifauna_fnc_updateHelpers.
* - It keeps the crows that circle (storm_fx_avifauna_fnc_updateCircle), and sends some over the fallen and over players who
*   are down (storm_fx_avifauna_fnc_updateFallen, storm_fx_avifauna_fnc_updateMarks).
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

// also while the birds are off: a Zeus that comes later gets the modules that keep the flocks away
[] call FUNC(updateHelpers);

private _values = [] call FUNC(getValues);
private _mode = _values get "mode";
private _record = GVAR(record);
if ( _mode isEqualTo MODE_OFF && { count _record isEqualTo 0 } ) exitWith {};

private _config = [] call FUNC(getConfig);
private _time = CBA_missionTime;

// the first time the birds are on: the namespace with the flocks, which every machine gets by itself, also one that joins later
[] call FUNC(startServer);

private _rate = [] call FUNC(getRate);
if ( _rate isNotEqualTo GETMGVAR(rate,-1) ) then {
    GVAR(rate) = _rate;
    publicVariable QGVAR(rate);
};

// for the machines of the shooters. Not under the name of the script variable, which would count before the setting from then on
private _sensitivity = _values get "sensitivity";
if ( _sensitivity isNotEqualTo GETMGVAR(sensitivityNow,-1) ) then {
    GVAR(sensitivityNow) = _sensitivity;
    publicVariable QGVAR(sensitivityNow);
};

// what the flocks do by themselves
private _calm = _config get "calm";
{
    private _flock = _y;
    private _flight = _flock get "flight";

    // it circles: the circle follows its object, and ends with its time, with its object or in a storm
    if ( "circle" in _flock ) then {
        [_flock] call FUNC(updateCircle);
        continue
    };

    if ( _flight isNotEqualTo [] ) then {
        if ( _time >= (_flight select 3) + (_flight select 4) ) then { [_flock] call FUNC(land) };
        continue
    };
    // it flew away for good: the end of this run deletes it, and it doesn't come back before
    if ( _flock get "isRemoved" ) then { continue };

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

    // a storm sends it to its retreat or out of the area, with the wind
    private _storm = [_flock] call FUNC(getStorm);
    if ( _storm > (_flock get "level") ) then {
        [_flock, _storm, (_flock get "position") vectorDiff ((vectorNormalized wind) vectorMultiply 100), false] call FUNC(takeOff);
        continue
    };

    // away from home: back when its home is calm again, it is calm itself, and no storm keeps it away
    if (
        (_flock get "level") > 0
        && { ([_flock get "homePosition", _flock get "fright", _time] call FUNC(getFright)) < _calm }
        && { ([_flock, true] call FUNC(getStorm)) isEqualTo 0 }
    ) then {
        [_flock, 0, _flock get "position", false] call FUNC(takeOff);
        continue
    };

    // a calm move to another plant, by day and where a player is near
    if (
        _time >= _flock get "timeMove"
        && { (_flock get "level") isEqualTo 0 }
        && { (_flock get "mood") isEqualTo "calm" }
        && { _flock get "isPublic" }
        && { _rate > 0 }
        && { !(_flock get "isFixed") }
    ) then {
        if ( ([_flock, 5, nil, false] call FUNC(takeOff)) isEqualTo [] ) then {
            _flock set ["timeMove", _time + ([_config get "kinds" get (_flock get "kind")] call FUNC(getMoveTime))];
        };
    };
} forEach _record;

// crows over the fallen while the birds are on, and over players who are down
if ( _mode isNotEqualTo MODE_OFF && { _time >= GETMGVAR(timeFallen,0) } ) then {
    GVAR(timeFallen) = _time + (_config get "fallen" get "tick");
    [] call FUNC(updateFallen);
};
[_mode isNotEqualTo MODE_OFF] call FUNC(updateMarks);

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
        ["kind",        _kind],
        ["targets",     _targets]
    ];

    // only the flocks that a player was near the last time. One that is only remembered is offered again by
    // storm_fx_avifauna_fnc_findPlaces, so it never makes a group have too many
    private _active = [];
    {
        if ( (_y get "kind") isEqualTo _kind && { _y get "isNear" } && { !(_y get "isFixed") } && { !(_y get "isRemoved") } ) then { _active pushBack [_y get "home", _x, NEVER + _x] };
    } forEach _record;

    {
        _x params ["_plant", "_data"];
        // a flock that is there already has its id here, a new plant where the birds would sit
        if ( _data isEqualType 0 ) then {
            _present pushBack _data;
        } else {
            // no new flock where it isn't calm, and none in a zone without birds
            if (
                count _present < _flocksMax
                && { ([_data select 0] call FUNC(getFright)) < _calm }
                && { !([_data select 0] call FUNC(isBlocked)) }
            ) then {
                private _flock = [_kind, _plant, _data] call FUNC(addFlock);
                // in a storm that it would flee from it is gone already, and comes when the storm is over. And some fly in by day
                if ( ([_flock] call FUNC(getStorm)) > 0 || { _rate > 0 && { random 1 < _config get "arriveshare" } } ) then {
                    _flock set ["level", 4];
                    _flock set ["place", objNull];
                };
                _present pushBack (_flock get "id");
            };
        };
    } forEach ([_targets, _request, _active, GVAR(definition), _time] call EFUNC(core_placement,selectPlaces));
} forEach _wanted;

{
    private _flock = _record get _x;
    _flock set ["isNear", _x in _present];
    // a flock that left the area is only remembered
    private _isGone = (_flock get "level") isEqualTo 4 && { (_flock get "flight") isEqualTo [] };
    // it flies away for good: the others see it until it is gone, and then nothing is left of it
    if ( _flock get "isRemoved" ) then {
        if ( _isGone ) then { [_flock] call FUNC(deleteFlock) };
        continue
    };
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
            [_flock] call FUNC(deleteFlock);
        };
    };
} forEach keys _record;
