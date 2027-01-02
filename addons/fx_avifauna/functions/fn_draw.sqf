#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns a random number that is the same on every machine: it only depends on the seed of a flock, the number of a slot and
* what the number is for. So all players hear the same call at the same time, and nothing has to be sent for it.
*
* Notes:
* - The three values become one whole number below 2^24, which the game can still tell apart from its neighbours.
*
* Arguments:
* 0: Seed of the flock, a whole number from 0 to SEED_COUNT - 1 <NUMBER>
* 1: Number of the slot, see storm_fx_avifauna_fnc_slot <NUMBER>
* 2: What the number is for, one of the DRAW values of script_component.hpp <NUMBER> (default: 0)
*
* Return Value:
* From 0 to 1 <NUMBER>
*
* Example:
* [_seed, floor (CBA_missionTime / 4), 0] call storm_fx_avifauna_fnc_draw
*
* Public: No
*/

params ["_seed", "_slot", ["_draw", 0]];

(_seed * SLOT_COUNT + ((_slot + _draw * floor (SLOT_COUNT / DRAWS)) mod SLOT_COUNT)) random 1
