#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: function of the Zeus modules for meteors and space debris. It happens at the module, or at the object it is attached to.
* The module is deleted.
*
* Notes:
* - Entries of the module class: storm_sfx_debris_event is the function for [position, isDangerous], storm_sfx_debris_isDangerous 0 or 1.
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
* [_logic, [], true] call storm_sfx_debris_fnc_moduleEvent
*
* Public: No
*/

params ["_logic", "", ["_activated", true]];

if ( !isServer || { !_activated } || { isNull _logic } ) exitWith {};

private _target = attachedTo _logic;
if ( isNull _target ) then { _target = _logic };
private _config = configOf _logic;
[getPosASL _target, getNumber (_config >> QGVAR(isDangerous)) isEqualTo 1] call (missionNamespace getVariable [getText (_config >> QGVAR(event)), {}]);

deleteVehicle _logic;
