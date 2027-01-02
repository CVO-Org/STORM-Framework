#include "..\script_component.hpp"

// "Never", in seconds
#define NEVER 1e10

/*
* Author: Zorn
* Returns after how many seconds a flock of a kind moves to another plant by itself: a random time between moveMin and moveMax of
* the kind.
*
* Arguments:
* 0: Kind of flock, a class of CfgStorm_Avifauna >> Kinds as storm_fx_avifauna_fnc_getConfig returns it <HASHMAP>
*
* Return Value:
* Seconds, a very large number if the kind stays in its plant <NUMBER>
*
* Example:
* [_kind] call storm_fx_avifauna_fnc_getMoveTime
*
* Public: No
*/

params ["_kind"];

private _moveMax = _kind get "movemax";
if ( _moveMax <= 0 ) exitWith { NEVER };

private _moveMin = _kind get "movemin";
_moveMin + random ((_moveMax - _moveMin) max 0)
