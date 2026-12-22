#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: handles the request for a single object.
*
* Arguments:
* 0: Position ASL <ARRAY>
* 1: Effect preset <STRING>
*
* Return Value:
* None
*
* Example:
* [getPosASL player, "storm_sfx_debris_Rocks"] call storm_sfx_debris_fnc_handleDrop
*
* Public: No
*/

params ["_position", "_name"];

private _values = [_name] call FUNC(getValues);
if ( count _values isEqualTo 0 ) exitWith {};

private _flight = [_values, _position] call FUNC(aimFlight);
if ( [_flight] call FUNC(traceFlight) ) then { [_flight, _values, ""] call FUNC(launch) };
