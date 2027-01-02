#include "..\script_component.hpp"

/*
* Author: Zorn
* Any machine: something of this machine has made a noise that frightens birds. The server is told at once only when a flock could
* take off from it. What the place remembers is collected and sent every few seconds, see storm_fx_avifauna_fnc_sendCells.
*
* Notes:
* - After the first shots of a fight no flock sits nearby any more, so nothing is sent per shot. A long fight costs one message
*   per machine every few seconds.
* - A flock could take off when it sits, or circles after it was startled, and notices the noise, see
*   storm_fx_avifauna_fnc_getPoints. A calm flock just outside that distance gets uneasy, which the server is told too. Uneasy,
*   it isn't told again.
*
* Arguments:
* 0: Position ASL <ARRAY>
* 1: Cause, a class of CfgStorm_Avifauna >> Causes in lower case <STRING>
* 2: Direction of a shot as a vector of length 1 <ARRAY> (default: none)
*
* Return Value:
* The server was told at once <BOOL>
*
* Example:
* [getPosASL player, "shot", player weaponDirection currentWeapon player] call storm_fx_avifauna_fnc_report
*
* Public: No
*/

// not _position: that is the place of a flock in its value
params ["_source", "_cause", ["_direction", []]];

private _namespace = GETMGVAR(flocks,objNull);
private _sensitivity = GETMGVAR(sensitivityNow,1);
if ( isNull _namespace || { _sensitivity <= 0 } ) exitWith { false };

private _config = [] call FUNC(getConfig);
private _causeConfig = _config get "causes" get _cause;
if ( isNil "_causeConfig" ) exitWith { false };

// for the place
if ( (_causeConfig get "place") isEqualTo 1 ) then {
    private _size = _config get "cellsize";
    private _key = [floor ((_source select 0) / _size), floor ((_source select 1) / _size)];
    GVAR(heard) set [_key, (GVAR(heard) getOrDefault [_key, 0]) + (_causeConfig get "points")];
};

// for the flocks
private _time = CBA_missionTime;
private _share = _config get "uneasyshare";
private _index = (allVariables _namespace) findIf {
    private _value = _namespace getVariable _x;
    if ( isNil "_value" || { (_x select [0, count FLOCK_PREFIX]) isNotEqualTo FLOCK_PREFIX } ) then {
        false
    } else {
        _value params FLOCK_PARAMS;
        private _place = [_position, _flight, _seed, _time] call FUNC(getPosition);
        (_flight param [0, ""]) in ["", "startle"]
        && {
            (([_place, _source, _cause, _direction, _sensitivity] call FUNC(getPoints)) select 0) > 0
            || {
                _flight isEqualTo []
                && { _mood isEqualTo "calm" }
                && { (([_place, _source, _cause, _direction, _sensitivity * _share] call FUNC(getPoints)) select 0) > 0 }
            }
        }
    };
};
if ( _index < 0 ) exitWith { false };

[QGVAR(noise), [_source, _cause, _direction]] call CBA_fnc_serverEvent;
true
