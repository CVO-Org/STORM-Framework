#include "..\script_component.hpp"

/*
* Author: Zorn
* Function of the modules that scare the nearest flock within SCARE_RADIUS metres, see storm_fx_avifauna_fnc_scare.
* - Eden (storm_fx_avifauna_Scare): on the server, when the module is activated, but not before the mission runs. With a
*   repeatable trigger it can run more than once.
* - Zeus (storm_fx_avifauna_Scare_Zeus): on the machine of the Zeus. The module is deleted, and the Zeus is told when there is
*   no flock.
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
* [_logic, [], true] call storm_fx_avifauna_fnc_moduleScare
*
* Public: No
*/

params ["_logic", "", ["_activated", true]];

if ( !local _logic || { !_activated } ) exitWith {};

private _position = getPosASL _logic;

// Zeus
if ( getNumber (configOf _logic >> QGVAR(isZeus)) > 0 ) exitWith {
    // the id that CBA_fnc_ownerEvent finds this machine by, also in singleplayer and in a saved game
    [QGVAR(scareZeus), [_position, CBA_clientID]] call CBA_fnc_serverEvent;
    deleteVehicle _logic;
};

// Eden. Modules run while the mission is still loading, and then no flock is there yet
[{ CBA_missionTime > 0 }, {
    params ["_position"];
    if ( !([_position] call FUNC(scare)) ) then {
        INFO_2("Module at %1: there is no flock within %2 m",_position,SCARE_RADIUS);
    };
}, [_position]] call CBA_fnc_waitUntilAndExecute;
