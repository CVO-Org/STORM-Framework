#include "..\script_component.hpp"

/*
* Author: Zorn
* onUpdate of the effect "avifauna", on the server: stores the intensity of the slot.
*
* Arguments:
* 0: Slot ID <STRING>
* 1: Effect preset <STRING>
* 2: Intensity right now <NUMBER>
*
* Return Value:
* None
*
* Example:
* ["avifauna", "storm_fx_avifauna_Scare", 0.5] call storm_fx_avifauna_fnc_update
*
* Public: No
*/

params ["_slot", "", "_intensity"];

// the slot doesn't exist if the preset was rejected
private _data = GVAR(storms) getOrDefault [_slot, []];
if ( _data isEqualTo [] ) exitWith {};

_data set [2, _intensity];
