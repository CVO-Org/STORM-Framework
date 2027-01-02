#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: tells all machines what a flock is and does right now, or that it is gone. The value goes into the namespace
* storm_fx_avifauna_flocks, which every machine has, also one that joins later.
*
* Notes:
* - The value: [revision, kind, count of birds, seed, mood, position ASL where it sits or will sit, flight]. The revision goes up with
*   every value, so a machine that gets the same flock on two ways knows which one is newer.
*
* Arguments:
* 0: Flock, see storm_fx_avifauna_fnc_addFlock <HASHMAP>
* 1: The other machines know it <BOOL> (default: true)
*
* Return Value:
* The value that was sent, empty if the flock is gone <ARRAY>
*
* Example:
* [_flock] call storm_fx_avifauna_fnc_publish
*
* Public: No
*/

params ["_flock", ["_isPublic", true]];

private _name = FLOCK_NAME(_flock get "id");

if ( !_isPublic ) exitWith {
    if ( _flock get "isPublic" ) then {
        GVAR(flocks) setVariable [_name, nil, true];
        _flock set ["isPublic", false];
    };
    []
};

// a circle of crows can be the first flock that is told, before the birds were ever on
[] call FUNC(startServer);

private _revision = (_flock get "revision") + 1;
_flock set ["revision", _revision];
_flock set ["isPublic", true];

private _value = [
    _revision,
    _flock get "kind",
    _flock get "count",
    _flock get "seed",
    _flock get "mood",
    _flock get "position",
    _flock get "flight"
];
GVAR(flocks) setVariable [_name, _value, true];

_value
