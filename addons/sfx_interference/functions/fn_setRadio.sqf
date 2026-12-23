#include "..\script_component.hpp"

// more would only be silence
#define MAX_LOSS 0.95

/*
* Author: Zorn
* Makes the radios of ACRE2 and TFAR receive a weaker signal, or a normal one again. Does nothing without these mods.
*
* Notes:
* - Only what this player receives changes. The storm is the same for everyone, so everyone hears the others badly.
* - The mods distort the voice themselves, as they do with every weak signal.
*
* Arguments:
* 0: How much weaker the signal is, 0 (normal) to 1 <NUMBER>
*
* Return Value:
* None
*
* Example:
* [0.5] call storm_sfx_interference_fnc_setRadio
*
* Public: No
*/

params ["_loss"];

_loss = (_loss max 0) min MAX_LOSS;

if ( !isNil "acre_api_fnc_setCustomSignalFunc" ) then { [_loss] call FUNC(setRadioACRE) };
if ( !isNil "TFAR_currentUnit" ) then { [_loss] call FUNC(setRadioTFAR) };
