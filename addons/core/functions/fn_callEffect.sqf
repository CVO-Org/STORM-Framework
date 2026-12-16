#include "..\script_component.hpp"

/*
* Author: Zorn
* Calls a function of an effect. Does nothing if the effect doesn't have it, onUpdate for example is optional.
*
* Arguments:
* 0: Effect <STRING>
* 1: Entry in CfgStorm_Effects, lower case <STRING>
* 2: Arguments for the function <ARRAY>
*
* Return Value:
* What the function returns, nil if there is none <ANY>
*
* Example:
* ["particle", "onremove", ["particle_Snow", "storm_fx_particle_Snow"]] call storm_core_fnc_callEffect
*
* Public: No
*/

params ["_effect", "_entry", "_arguments"];

private _name = (["CfgStorm_Effects", _effect] call FUNC(loadClass)) getOrDefault [_entry, ""];
if ( _name isEqualTo "" ) exitWith {};

private _function = missionNamespace getVariable _name;
if ( isNil "_function" ) exitWith {
    ERROR_3("Effect '%1': the function '%2' of %3 doesn't exist",_effect,_name,_entry);
};

_arguments call _function;
