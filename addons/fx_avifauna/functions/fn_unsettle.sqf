#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: a flock that sits calmly gets uneasy for uneasyTime seconds: it stays where it is and calls more. That is what a noise
* just outside its distance does, and a neighbour flock that flew off without taking it along.
*
* Arguments:
* 0: Flock, see storm_fx_avifauna_fnc_addFlock <HASHMAP>
*
* Return Value:
* It got uneasy <BOOL>
*
* Example:
* [_flock] call storm_fx_avifauna_fnc_unsettle
*
* Public: No
*/

params ["_flock"];

if ( (_flock get "flight") isNotEqualTo [] || { (_flock get "mood") isNotEqualTo "calm" } ) exitWith { false };

_flock set ["mood", "uneasy"];
_flock set ["timeMood", CBA_missionTime + (([] call FUNC(getConfig)) get "uneasytime")];
if ( _flock get "isPublic" ) then { [_flock] call FUNC(publish) };
true
