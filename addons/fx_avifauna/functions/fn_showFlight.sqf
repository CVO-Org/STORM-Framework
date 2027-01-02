#include "..\script_component.hpp"

// A flock that is sent somewhere else while it flies: its birds follow each other this much closer
#define LAG_AIRBORNE 0.4
// The birds of a flock are deleted when the flock is this many times the distance away up to which it is drawn
#define DRAW_MARGIN 1.25

/*
* Author: Zorn
* Client: a flock flies, and this machine shows its birds from now on. Every bird is an object of this machine alone. It is
* created when it leaves the plant, moved in every frame, and deleted when it lands, see storm_fx_avifauna_fnc_moveBirds.
* A bird that sits is never shown: the model of the game has no bird that sits.
*
* Notes:
* - storm_fx_avifauna_shows holds the shows, name of the flock -> hashmap: "flight", "position", "seed", "look" (see
*   storm_fx_avifauna_fnc_getBirdPosition), "vehicle" (class of a bird), "birds" (objects, objNull while a bird sits),
*   "states" (of every bird [position ASL, direction or [0, 0, 0], bank in degrees] of the last frame, or [] while it
*   sits),
*   "speed" (metres per second of a bird that catches up) and "distance" (metres beyond which the birds are deleted).
* - The setting "Visible birds" says which share of a flock is shown. Any share above 0 shows at least one bird.
* - A flock that is further away than "drawDistance" of its species is not shown. storm_fx_avifauna_fnc_showTick looks again every second, also for a machine
*   that joins while a flock flies.
* - A new flight while the birds are in the air: they keep flying and turn to the new path. Those that are still in the
*   plant come out at once.
*
* Arguments:
* 0: Name of the flock, see FLOCK_NAME <STRING>
* 1: Value of the flock, see storm_fx_avifauna_fnc_publish <ARRAY>
* 2: Also far away from the camera, for the tests <BOOL> (default: false)
*
* Return Value:
* Its birds are shown <BOOL>
*
* Example:
* ["flock_3", storm_fx_avifauna_flocks getVariable "flock_3"] call storm_fx_avifauna_fnc_showFlight
*
* Public: No
*/

params ["_name", "_value", ["_isTest", false]];

if ( !hasInterface ) exitWith { false };

_value params FLOCK_PARAMS;
private _share = GETMGVAR(set_visible,1);
if ( _share <= 0 || { _flight isEqualTo [] } ) exitWith { false };

private _config = [] call FUNC(getConfig);
private _kindConfig = _config get "kinds" get _kind;
private _species = _config get "species" get toLowerANSI (_kindConfig get "species");
private _time = CBA_missionTime;

private _distance = _species get "drawdistance";
private _center = [_position, _flight, _seed, _time] call FUNC(getPosition);
if ( !_isTest && { (AGLToASL positionCameraToWorld [0, 0, 0]) distance _center > _distance } ) exitWith { false };

private _lag = _species get "lag";
private _isPerched = true;
private _show = GVAR(shows) get _name;
if ( isNil "_show" ) then {
    private _birds = [];
    _birds resize [ceil (_count * _share), objNull];
    _show = createHashMapFromArray [
        ["vehicle", _species get "vehicle"],
        ["birds",   _birds],
        ["states",  _birds apply { [] }]
    ];
    GVAR(shows) set [_name, _show];
} else {
    private _birds = _show get "birds";
    if ( _birds findIf { !isNull _x } >= 0 ) then {
        _isPerched = false;
        _lag = _lag * LAG_AIRBORNE;
        // a bird that sits comes out of the plant it is in: where the last flight started, or where it ended
        private _states = _show get "states";
        {
            if ( _x isEqualTo [] ) then {
                private _place = ([_show get "position", _show get "flight", _show get "seed", _forEachIndex, _show get "look", _time] call FUNC(getBirdPosition)) select 0;
                _states set [_forEachIndex, [_place, [0, 0, 0], 0]];
            };
        } forEach _states;
    };
};

_show set ["flight", _flight];
_show set ["position", _position];
_show set ["seed", _seed];
_show set ["look", [_lag, _species get "spreadmin", _species get "spreadmax", _isPerched]];
// a flock with the wind behind it is faster than its kind
private _speed = (_kindConfig get "speed") max (((_flight select 1) distance (_flight select 2)) / ((_flight select 4) max 0.1));
_show set ["speed", _speed * (_species get "chase")];
_show set ["distance", _distance * DRAW_MARGIN];

if ( isNil QGVAR(showHandler) ) then {
    GVAR(showTime) = _time;
    GVAR(showHandler) = [{ [] call FUNC(moveBirds) }] call CBA_fnc_addPerFrameHandler;
};

true
