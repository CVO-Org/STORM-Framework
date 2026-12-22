#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: dust on visible ACE goggles. Outside, with eye protection, a counter fills with the preset (gogglesDust) and the
* intensity. Each DUST_STAGE points ACE puts the next stage of dust on the lens, which stays until the player wipes.
*
* Notes:
* - Without ACE goggles, with their effects off (0 or 1), or without visible goggles nothing happens: ACE would darken
*   the eyes instead. A helmet with a visor protects, but isn't goggles for ACE.
*
* Arguments:
* 0: Values of the preset <HASHMAP>
* 1: Intensity <NUMBER>
*
* Return Value:
* None
*
* Example:
* [["storm_sfx_blink_Sand"] call storm_sfx_blink_fnc_getValues, 1] call storm_sfx_blink_fnc_addDust
*
* Public: No
*/

params ["_preset", "_intensity"];

private _rate = (_preset getOrDefault ["gogglesdust", 0]) * _intensity;
if ( _rate <= 0 ) exitWith {};

if (
    isNil "ace_goggles_fnc_applyDustEffect"
    || { !(missionNamespace getVariable ["ace_goggles_effects", 0] in [2, 3]) }
    || { !([player] call EFUNC(core,isOutside)) }
    || { !([player] call ace_goggles_fnc_isGogglesVisible) }
) exitWith {};

GVAR(dust) = GVAR(dust) + _rate * TICK;
if ( GVAR(dust) < DUST_STAGE ) exitWith {};

GVAR(dust) = 0;
[] call ace_goggles_fnc_applyDustEffect;
