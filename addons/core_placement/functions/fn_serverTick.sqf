#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: one run of the loop of a type. Asks the effect what it wants, picks the places, sends the list, and ends the loop when
* nothing is wanted any more. Can also be called between two runs, when something must not wait. Without a loop it does nothing.
*
* Arguments:
* 0: Type, see storm_core_placement_fnc_register <STRING>
*
* Return Value:
* None
*
* Example:
* ["leafabscission"] call storm_core_placement_fnc_serverTick
*
* Public: No
*/

params ["_type"];

// Called from a script that can suspend, a second tick could run in the middle of this one, and both would create the same things
if ( canSuspend ) exitWith { isNil { [_type] call FUNC(serverTick) }; };

private _state = GETMGVAR(server,createHashMap) get _type;
if ( isNil "_state" ) exitWith {};
private _definition = GVAR(types) get _type;

private _targets = [] call FUNC(getTargets);
private _request = [_targets] call (_definition get "getRequest");
private _active = [];
if ( count _request > 0 ) then {
    _active = [_targets, _request, _state get "active", _definition, CBA_missionTime] call FUNC(selectPlaces);
};
_state set ["active", _active];

private _list = [_active] call (_definition get "getList");
[_type, _list] call FUNC(sendList);

if ( _list isNotEqualTo [] || { [] call (_definition get "isNeeded") } ) exitWith {};

[_state get "handle"] call CBA_fnc_removePerFrameHandler;
GVAR(server) deleteAt _type;
[] call (_definition get "onStop");
