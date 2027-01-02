#include "..\script_component.hpp"

/*
* Author: Zorn
* onRemove of the effect "avifauna", on the server: the storm of the slot is over. The flocks come back by themselves when their
* home is calm, see storm_fx_avifauna_fnc_serverTick.
*
* Arguments:
* 0: Slot ID <STRING>
*
* Return Value:
* None
*
* Example:
* ["avifauna"] call storm_fx_avifauna_fnc_remove
*
* Public: No
*/

params ["_slot"];

GVAR(storms) deleteAt _slot;
