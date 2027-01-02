#include "..\script_component.hpp"

/*
* Author: Zorn
* Server, with every run of storm_fx_avifauna_fnc_serverTick: crows circle over players who are down, see
* storm_fx_avifauna_fnc_addCircle. Setting "Crows mark players": off, the unconscious, or the unconscious and the dead. Off
* by default, because it gives their position away.
*
* Notes:
* - By day, while the birds are on, "delay" seconds of CfgStorm_Avifauna >> Mark after the player went down or died, and not
*   in a zone without birds. While a storm is on that birds flee from (storm_fx_avifauna_storms) no crows are sent: they
*   come when it is over.
* - Unconscious is what ACE says (ACE_isUnconscious), or the game (lifeState "INCAPACITATED").
* - Once each time a player goes down: crows that a shot drove away don't come again. The circle ends when the player is
*   up again.
* - A dead body is that of a player if the server has seen a player in it: it marks the units of all players while the
*   setting is on. The body of a player who died before that is not marked.
* - Over a body the crows stay as long as any circle, over a player who dies under them too.
*
* Arguments:
* 0: The birds are on <BOOL> (default: true)
* 1: Sun or moon, 0 night, 1 day <NUMBER> (default: now)
* 2: Units of the players <ARRAY> (default: all players)
*
* Return Value:
* None
*
* Example:
* [] call storm_fx_avifauna_fnc_updateMarks
*
* Public: No
*/

params [ ["_isOn", true], ["_sun", sunOrMoon], ["_units", allPlayers] ];

private _mark = [0, round GETMGVAR(set_mark,0)] select (_isOn && { _sun >= 0.5 });
private _circles = (values GVAR(record)) select { "circle" in _x && { (_x get "circle" get "cause") isEqualTo "mark" } };
if ( _mark isEqualTo 0 && { _circles isEqualTo [] } ) exitWith {};

private _config = [] call FUNC(getConfig);
private _delay = _config get "mark" get "delay";
private _time = CBA_missionTime;
private _isStorm = (values GVAR(storms)) findIf { (_x select 2) > 0 } >= 0;

private _fnc_isDown = {
    params ["_unit"];
    alive _unit && { _unit getVariable ["ACE_isUnconscious", false] || { (lifeState _unit) isEqualTo "INCAPACITATED" } }
};

// a circle ends when its player is up again, or with the setting. Over a body it doesn't stay for ever
{
    private _circle = _x get "circle";
    private _target = _circle get "target";
    private _isKept = _mark > 0 && { _target isEqualType objNull } && { !isNull _target } && { [_target] call _fnc_isDown || { !alive _target && { _mark >= 2 } } };
    if ( !_isKept ) then {
        [_x] call FUNC(endCircle);
        continue
    };
    if ( !alive _target && { (_circle get "timeEnd") < 0 } ) then {
        private _times = _config get "circle";
        _circle set ["timeEnd", _time + (_times get "timemin") + random ((_times get "timemax") - (_times get "timemin"))];
    };
} forEach _circles;

if ( _mark isEqualTo 0 ) exitWith {};

{
    if ( !alive _x || { !(_x isKindOf "CAManBase") } ) then { continue };
    // so that the server knows its body as that of a player
    _x setVariable [QGVAR(isPlayer), true];

    if ( !([_x] call _fnc_isDown) ) then {
        _x setVariable [QGVAR(timeDown), nil];
        continue
    };
    private _since = _x getVariable QGVAR(timeDown);
    if ( isNil "_since" ) then {
        _since = _time;
        _x setVariable [QGVAR(timeDown), _time];
    };
    // -1: the crows have been sent for this time
    if ( _since >= 0 && { _time - _since >= _delay } && { !_isStorm } ) then {
        _x setVariable [QGVAR(timeDown), -1];
        if ( !([getPosASL _x] call FUNC(isBlocked)) ) then { [_x, 0, -1, objNull, "mark"] call FUNC(addCircle) };
    };
} forEach _units;

if ( _mark >= 2 ) then {
    {
        if ( !(_x getVariable [QGVAR(isPlayer), false]) || { _x getVariable [QGVAR(isMarked), false] } ) then { continue };
        private _since = _x getVariable QGVAR(timeDead);
        if ( isNil "_since" ) then {
            _since = _time;
            _x setVariable [QGVAR(timeDead), _time];
        };
        if ( _time - _since >= _delay && { !_isStorm } ) then {
            _x setVariable [QGVAR(isMarked), true];
            if ( !([getPosASL _x] call FUNC(isBlocked)) ) then { [_x, 0, 0, objNull, "mark"] call FUNC(addCircle) };
        };
    } forEach allDeadMen;
};
