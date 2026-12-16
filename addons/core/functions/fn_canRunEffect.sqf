#include "..\script_component.hpp"

/*
* Author: Zorn
* Checks if this machine handles an effect right now, see runOn in CfgStorm_Effects.
*
* Arguments:
* 0: Effect <STRING>
*
* Return Value:
* Effect runs here. Always false for "client" while there is no player unit, and for an effect that isn't loaded <BOOL>
*
* Example:
* ["particle"] call storm_core_fnc_canRunEffect
*
* Public: No
*/

params ["_effect"];

private _runOn = (["CfgStorm_Effects", _effect] call FUNC(loadClass)) getOrDefault ["runon", ""];

switch ( toLowerANSI _runOn ) do {
    case "server": { isServer };
    case "client": { hasInterface && { !isNull player } };
    case "all":    { true };
    default        { false };
}
