#include "..\script_component.hpp"

// Tries to find a plant to fly to, and the angle to both sides of the way away from the cause in which it is looked for
#define TRIES 6
#define SPREAD 60
// Metres around a point on that way in which a plant is looked for, at least
#define PLANT_RADIUS 60
// Metres per second a flock makes at least, also against the wind, and the share of the wind that carries it
#define SPEED_MIN 6
#define WIND_SHARE 0.5
// Metres a startled flock rises, at least and at most
#define STARTLE_RISE_MIN 18
#define STARTLE_RISE_MAX 40
// Metres above the ground at which a flock leaves the area or comes back to it
#define FAR_HEIGHT 90

/*
* Author: Zorn
* Server: a flock takes off. The whole flight is one value: from where, to where, when and for how long. Every machine works out the
* same path from it (storm_fx_avifauna_fnc_getPosition), and the server knows where the flock is at any moment.
*
* Notes:
* - Level 0: back home, from where it sits, or from arriveDistance away if it was gone. 1: startled, it circles and comes back into its plant.
*   2: to a plant nearby, away from the cause. 3: to a retreat, which the flocks of the same area share for the whole mission.
*   4: it leaves the area. A level that finds no plant becomes the next one.
*   5: a calm move to a plant nearby, which is its home from then on. Without a plant it stays.
* - The flight is [pattern, from ASL, to ASL, time of the take-off, seconds, metres it rises], with the patterns "home", "arrive",
*   "startle", "nearby", "retreat", "leave" and "move". The take-off is sentinelTime seconds after this call, for the call of the sentinel.
* - The wind is in the seconds: a flock is faster with the wind than against it.
* - "Flocks in the air at most": when that many flocks fly within the radius of the players already, this one isn't shown. Its plant
*   falls silent, and it sits in the new place when its flight is over. Kinds with alwaysFlies = 1 are always shown.
* - Flocks nearby may take off too, see the cause "contagion". That doesn't spread further. A neighbour that stays gets uneasy.
* - A flock that circles (storm_fx_avifauna_fnc_addCircle) has no plant to come back to: it never is only startled, and the
*   plant it flies to is its home from then on. It is a flock like any other when it has landed there. If it leaves the area,
*   it is gone for good. It is always shown, and doesn't count for "Flocks in the air at most".
*
* Arguments:
* 0: Flock, see storm_fx_avifauna_fnc_addFlock <HASHMAP>
* 1: Level, 0 to 5 <NUMBER>
* 2: Position ASL of what it flees from <ARRAY> (default: where it is)
* 3: Flocks nearby may take off too <BOOL> (default: true)
*
* Return Value:
* The flight, empty if the flock stays <ARRAY>
*
* Example:
* [_flock, 2, getPosASL player] call storm_fx_avifauna_fnc_takeOff
*
* Public: No
*/

params ["_flock", "_level", "_cause", ["_canSpread", true]];

private _config = [] call FUNC(getConfig);
private _kindName = _flock get "kind";
private _kind = _config get "kinds" get _kindName;
private _time = CBA_missionTime;
private _seed = _flock get "seed";

private _from = [_flock get "position", _flock get "flight", _seed, _time] call FUNC(getPosition);
if ( isNil "_cause" ) then { _cause = _from };

// it circles: there is no plant to come back to
private _wasCircling = "circle" in _flock;
if ( _wasCircling && { _level in [0, 1] } ) then { _level = 2 };
// the way away from the cause. Right on top of it, any way
private _away = [_cause getDir _from, random 360] select (_cause distance2D _from < 1);

// a plant of the kind in a ring around the flock, on the side away from the cause, in which no other flock sits or lives,
// and which is in no zone without birds: [plant, [perch ASL, height]] or []
private _fnc_findPlant = {
    params ["_distanceMin", "_distanceMax"];
    private _taken = [];
    { _taken pushBack (_y get "home"); _taken pushBack (_y get "place") } forEach GVAR(record);
    private _request = createHashMapFromArray [["kind", _kindName]];
    private _found = [];
    for "_try" from 1 to TRIES do {
        private _center = _from getPos [_distanceMin + random (_distanceMax - _distanceMin), _away - SPREAD + random (2 * SPREAD)];
        _found = [_center, ((_distanceMax - _distanceMin) / 4) max PLANT_RADIUS, 1, _request] call (GVAR(definition) get "findPlants");
        _found = _found select { !((_x select 0) in _taken) && { !([(_x select 1) select 0] call FUNC(isBlocked)) } };
        if ( _found isNotEqualTo [] ) exitWith {};
    };
    _found param [0, []]
};

private _pattern = "";
private _place = _flock get "place";
private _to = _flock get "position";
private _newLevel = _flock get "level";

if ( _level isEqualTo 0 ) then {
    _pattern = "home";
    _place = _flock get "home";
    _to = _flock get "homePosition";
    // it was gone: it comes back from far away
    if ( _newLevel isEqualTo 4 ) then {
        _pattern = "arrive";
        _from = AGLToASL ((ASLToAGL _to) getPos [_kind get "arrivedistance", random 360]);
        _from set [2, ((getTerrainHeightASL _from) max 0) + FAR_HEIGHT];
    };
    _newLevel = 0;
};

if ( _level isEqualTo 1 ) then {
    _pattern = "startle";
    // from the air, it still comes back into its plant
    _from = _to;
};

if ( _level isEqualTo 2 ) then {
    private _found = [_kind get "nearbymin", _kind get "nearbymax"] call _fnc_findPlant;
    if ( _found isEqualTo [] ) then {
        _level = 3;
    } else {
        _pattern = "nearby";
        _place = _found select 0;
        _to = (_found select 1) select 0;
        _newLevel = 2;
    };
};

if ( _level isEqualTo 5 ) then {
    private _found = [_kind get "nearbymin", _kind get "nearbymax"] call _fnc_findPlant;
    if ( _found isNotEqualTo [] ) then {
        _pattern = "move";
        _place = _found select 0;
        _to = (_found select 1) select 0;
        _flock set ["home", _place];
        _flock set ["homePosition", _to];
    };
};
if ( _pattern isEqualTo "" && { _level isEqualTo 5 } ) exitWith { [] };

if ( _level isEqualTo 3 ) then {
    // the retreat of the area around its home, if there is one, the flock isn't in it already, and it is in no zone without birds
    private _size = _config get "cellsize";
    private _homePosition = _flock get "homePosition";
    private _key = [floor ((_homePosition select 0) / _size), floor ((_homePosition select 1) / _size)];
    private _found = GVAR(retreats) getOrDefault [_key, []];
    if ( _found isNotEqualTo [] && {
        isNull (_found select 0)
        || { damage (_found select 0) >= 1 }
        || { (_found select 0) isEqualTo _place }
        || { [(_found select 1) select 0] call FUNC(isBlocked) }
    } ) then { _found = [] };
    if ( _found isEqualTo [] ) then {
        _found = [_kind get "retreatmin", _kind get "retreatmax"] call _fnc_findPlant;
        if ( _found isNotEqualTo [] ) then { GVAR(retreats) set [_key, _found] };
    };
    if ( _found isEqualTo [] ) then {
        _level = 4;
    } else {
        _pattern = "retreat";
        _place = _found select 0;
        _to = (_found select 1) select 0;
        _newLevel = 3;
    };
};

if ( _level isEqualTo 4 ) then {
    _pattern = "leave";
    _place = objNull;
    _to = AGLToASL ((ASLToAGL _from) getPos [_kind get "leavedistance", _away]);
    _to set [2, ((getTerrainHeightASL _to) max 0) + FAR_HEIGHT];
    _newLevel = 4;
};

// the circle is over. The plant it flies to is its home, and without one nothing of it is left when it is gone
if ( _wasCircling ) then {
    _flock deleteAt "circle";
    [_flock] call FUNC(removeHelper);
    if ( _pattern isEqualTo "leave" ) then {
        _flock set ["isRemoved", true];
    } else {
        _flock set ["home", _place];
        _flock set ["homePosition", _to];
        _flock set ["isSettling", true];
        _newLevel = 0;
    };
};

// how long it takes, and how high it goes
private _duration = 0;
private _rise = 0;
if ( _pattern isEqualTo "startle" ) then {
    _duration = (_kind get "startlemin") + random ((_kind get "startlemax") - (_kind get "startlemin"));
    _rise = STARTLE_RISE_MIN + random (STARTLE_RISE_MAX - STARTLE_RISE_MIN);
} else {
    private _line = _to vectorDiff _from;
    private _length = vectorMagnitude _line;
    private _speed = ((_kind get "speed") + WIND_SHARE * (wind vectorDotProduct (vectorNormalized _line))) max SPEED_MIN;
    _duration = _length / _speed;
    _rise = ((_kind get "flightmin") + random ((_kind get "flightmax") - (_kind get "flightmin"))) min (_length / 3);
};

private _flight = [_pattern, _from, _to, _time + (_config get "sentineltime"), _duration, _rise];

// too many in the air already: this one isn't shown
private _isHidden = false;
private _isShown = _flock get "isPublic" || { _flock get "isHidden" };
if ( (_kind get "alwaysflies") isNotEqualTo 1 && { _isShown } && { !_wasCircling } ) then {
    private _radius = (_config get "radius") * (_config get "margin");
    private _flying = {
        (_x get "flight") isNotEqualTo []
        && { !(_x get "isHidden") }
        && { _x get "isPublic" }
        && { (_config get "kinds" get (_x get "kind") get "alwaysflies") isNotEqualTo 1 }
        && { !("circle" in _x) }
        && { (_x get "id") isNotEqualTo (_flock get "id") }
        && { ([_x get "position", _x get "flight", _x get "seed", _time] call FUNC(getPosition)) distance2D _from <= _radius }
    } count (values GVAR(record));
    _isHidden = _flying >= round GETMGVAR(set_airMax,3);
};

_flock set ["flight", _flight];
_flock set ["place", _place];
_flock set ["position", _to];
_flock set ["level", _newLevel];
_flock set ["mood", "flight"];
_flock set ["timeMove", _time + _duration + ([_kind] call FUNC(getMoveTime))];
_flock set ["isHidden", _isHidden];
_flock set ["timeReaction", _time + (_config get "reactiontime")];

if ( _isShown ) then {
    if ( _isHidden ) then {
        [_flock, false] call FUNC(publish);
    } else {
        // the message tells every machine at once, the namespace tells those that join later
        [QGVAR(takeOff), [FLOCK_NAME(_flock get "id"), [_flock] call FUNC(publish)]] call CBA_fnc_globalEvent;
    };
};

if ( _canSpread ) then {
    private _contagion = _config get "causes" get "contagion";
    private _sensitivity = ([] call FUNC(getValues)) get "sensitivity";
    {
        if (
            (_y get "flight") isEqualTo []
            && { (_y get "level") isNotEqualTo 4 }
            && { _x isNotEqualTo (_flock get "id") }
            && { (_y get "position") distance _from <= (_contagion get "distance") * _sensitivity }
        ) then {
            if ( random 1 < (_contagion get "chance") * _sensitivity ) then {
                [{
                    params ["_id", "_position", "_points"];
                    private _neighbour = GVAR(record) get _id;
                    if ( !isNil "_neighbour" ) then { [_neighbour, _points, _position, "contagion"] call FUNC(frighten) };
                }, [_x, _from, (_contagion get "points") * _sensitivity], (_contagion get "delaymin") + random ((_contagion get "delaymax") - (_contagion get "delaymin"))] call CBA_fnc_waitAndExecute;
            } else {
                [_y] call FUNC(unsettle);
            };
        };
    } forEach GVAR(record);
};

_flight
