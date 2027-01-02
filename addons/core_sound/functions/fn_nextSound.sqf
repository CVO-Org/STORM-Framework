#include "..\script_component.hpp"

/*
* Author: Zorn
* Takes the next sound of a slot: every sound once, in random order, then all of them again.
*
* Arguments:
* 0: Values of the slot <HASHMAP>
*
* Return Value:
* Class in CfgSounds <STRING>
*
* Example:
* [storm_core_sound_slots get _slot] call storm_core_sound_fnc_nextSound
*
* Public: No
*/

params ["_data"];

if ( (_data get "queue") isEqualTo [] ) then { _data set ["queue", +(_data get "sounds")] };

private _queue = _data get "queue";
_queue deleteAt (floor random count _queue)
