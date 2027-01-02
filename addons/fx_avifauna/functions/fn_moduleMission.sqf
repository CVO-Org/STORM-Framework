#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: function of the Eden module "Birds: in this mission" (storm_fx_avifauna_Mission). Its attributes say whether the
* mission has birds, how many, and how easily they are frightened. They count before the CBA settings of the server, and a
* script variable counts before them, see storm_fx_avifauna_fnc_getValues.
*
* Notes:
* - A mission has one of these modules. With more of them, the one that runs last counts.
*
* Arguments:
* 0: Module <OBJECT>
* 1: Synchronised units <ARRAY>
* 2: Activated <BOOL>
*
* Return Value:
* None
*
* Example:
* [_logic, [], true] call storm_fx_avifauna_fnc_moduleMission
*
* Public: No
*/

params ["_logic", "", ["_activated", true]];

if ( !isServer || { !_activated } || { isNull _logic } ) exitWith {};

if ( !isNil QGVAR(module) ) then { WARNING("There is more than one module 'Birds: in this mission'. The one that runs last counts") };

// the attributes are in percent
GVAR(module) = createHashMapFromArray [
    ["mode",        _logic getVariable ["Mode", MODE_TERRAIN]],
    ["amount",      ((_logic getVariable ["Amount", 100]) / 100) max 0 min 2],
    ["sensitivity", ((_logic getVariable ["Sensitivity", 100]) / 100) max 0 min 2]
];

INFO_1("Birds of the mission: %1",GVAR(module));
