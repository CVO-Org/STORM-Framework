#include "..\script_component.hpp"

// TFAR multiplies every distance with it: 2 is half the range
#define FACTOR "tf_receivingDistanceMultiplicator"
// TFAR is silent beyond the range of a radio. So the distance is at most 5 times as far, or only those next to each other had contact
#define MAX_LOSS 0.8

/*
* Author: Zorn
* Sets the factor for the distance of received radios that TFAR reads from the unit of the player, or gives the old one back.
*
* Notes:
* - storm_sfx_interference_tfar holds the unit, our value and the value from before ("" if there was none).
* - After a respawn the new unit gets the variables of the dead one, so our value can already be there.
* - TFAR distorts a voice by its distance, compared with the range of the radio. There is no value for the signal alone.
* - If the mission changes the factor during the storm, its value counts as the one from before.
*
* Arguments:
* 0: How much weaker the signal is, 0 (normal) to 1 <NUMBER>
*
* Return Value:
* None
*
* Example:
* [0.5] call storm_sfx_interference_fnc_setRadioTFAR
*
* Public: No
*/

params ["_loss"];

(missionNamespace getVariable [QGVAR(tfar), [objNull, -1, ""]]) params ["_oldUnit", "_oldValue", "_before"];

private _fnc_restore = {
    params ["_target"];
    if ( (_target getVariable [FACTOR, ""]) isNotEqualTo _oldValue ) exitWith {};
    _target setVariable [FACTOR, if ( _before isEqualTo "" ) then { nil } else { _before }];
};

private _unit = TFAR_currentUnit;
if ( !isNull _oldUnit && { _oldUnit isNotEqualTo _unit } ) then { [_oldUnit] call _fnc_restore };

if ( _loss <= 0 ) exitWith {
    if ( !isNull _unit ) then { [_unit] call _fnc_restore };
    GVAR(tfar) = nil;
};
if ( isNull _unit ) exitWith {};

private _current = _unit getVariable [FACTOR, ""];
if ( _current isNotEqualTo _oldValue ) then { _before = _current };

private _value = ([_before, 1] select (_before isEqualTo "")) / (1 - (_loss min MAX_LOSS));
_unit setVariable [FACTOR, _value];
GVAR(tfar) = [_unit, _value, _before];
