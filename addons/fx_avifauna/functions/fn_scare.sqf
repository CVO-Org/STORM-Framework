#include "..\script_component.hpp"

/*
* Author: Zorn
* Scares the nearest flock around a place: it takes off and moves to a plant nearby, away from the place, and flocks next to it
* may follow. Used by the modules, also usable in scripts. Can be called on any machine, the server handles it.
*
* Notes:
* - It works whatever the setting "Sensitivity" says, and also for a flock that is used to noise.
* - The flock is as afraid as after a shot: it comes back after some minutes, see the setting "Quiet time".
* - Only a flock that sits, circles over its plant, or circles over a place (storm_fx_avifauna_fnc_addCircle) is taken: not
*   one that has left the area or is on its way somewhere.
* - Without a free plant nearby the flock flies to its retreat, and without one it leaves the area, see
*   storm_fx_avifauna_fnc_takeOff.
*
* Arguments:
* 0: Position, or an object <ARRAY, OBJECT>
* 1: Metres around it in which the nearest flock is taken <NUMBER> (default: 100)
*
* Return Value:
* A flock took off. Always false on a machine that isn't the server: it only passes the call on <BOOL>
*
* Example:
* [getPosASL player] call storm_fx_avifauna_fnc_scare
*
* Public: Yes
*/

params [ ["_position", [0, 0, 0], [[], objNull]], ["_radius", SCARE_RADIUS, [0]] ];

if ( !isServer ) exitWith {
    [QGVAR(scare), _this] call CBA_fnc_serverEvent;
    false
};
// a module or a script may call it scheduled
if ( canSuspend ) exitWith { [FUNC(scare), _this] call CBA_fnc_directCall };

if ( _position isEqualType objNull ) then { _position = getPosASL _position };
private _time = CBA_missionTime;

private _nearest = createHashMap;
private _distanceMin = _radius;
{
    if ( _x get "isRemoved" || { (_x get "level") isEqualTo 4 } || { !(((_x get "flight") param [0, ""]) in ["", "startle", "circle"]) } ) then { continue };
    private _distance = ([_x get "position", _x get "flight", _x get "seed", _time] call FUNC(getPosition)) distance2D _position;
    if ( _distance <= _distanceMin ) then {
        _distanceMin = _distance;
        _nearest = _x;
    };
} forEach (values GVAR(record));
if ( count _nearest isEqualTo 0 ) exitWith { false };

// afraid enough to stay away for a while
private _kind = ([] call FUNC(getConfig)) get "kinds" get (_nearest get "kind");
_nearest set ["fright", [_kind get "level2", _nearest get "fright", _time] call FUNC(addPoints)];

([_nearest, 2, _position, true] call FUNC(takeOff)) isNotEqualTo []
