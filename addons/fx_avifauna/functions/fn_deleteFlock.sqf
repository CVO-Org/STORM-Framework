#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: a flock goes for good. At once, or it flies out of the area first and is deleted when it is gone, see
* storm_fx_avifauna_fnc_serverTick. Its helper objects go with it.
*
* Notes:
* - A flock that nobody would see fly is deleted at once: one that has left the area already, and one that the other machines
*   don't know.
* - It changes the record: don't call it from a forEach over the record itself. One over its keys or its values is fine.
*
* Arguments:
* 0: Flock, see storm_fx_avifauna_fnc_addFlock <HASHMAP>
* 1: At once. False lets it fly away <BOOL> (default: true)
* 2: Position ASL it flies away from <ARRAY> (default: where it is, so it takes any way)
*
* Return Value:
* None
*
* Example:
* [_flock, false] call storm_fx_avifauna_fnc_deleteFlock
*
* Public: No
*/

params ["_flock", ["_isInstant", true], ["_cause", []]];

[_flock] call FUNC(removeHelper);

private _isGone = (_flock get "level") isEqualTo 4 && { (_flock get "flight") isEqualTo [] };
if ( _isInstant || { _isGone } || { !(_flock get "isPublic") && { !(_flock get "isHidden") } } ) exitWith {
    [_flock, false] call FUNC(publish);
    GVAR(record) deleteAt (_flock get "id");
};

_flock set ["isRemoved", true];
// on its way out of the area already
if ( ((_flock get "flight") param [0, ""]) isEqualTo "leave" ) exitWith {};

if ( _cause isEqualTo [] ) then {
    _cause = [_flock get "position", _flock get "flight", _flock get "seed"] call FUNC(getPosition);
};
[_flock, 4, _cause, false] call FUNC(takeOff);
