#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: creates the namespace with the flocks, storm_fx_avifauna_flocks, which every machine gets by itself, also one that
* joins later, and starts the part of the birds that runs on every machine.
*
* Notes:
* - Once: the first time the birds are on, or the first time a flock is told to the machines, whichever comes first. A
*   circle of crows can be the first thing of a mission in which the birds are off, see storm_fx_avifauna_fnc_addCircle.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_fx_avifauna_fnc_startServer
*
* Public: No
*/

if ( !isNil QGVAR(flocks) ) exitWith {};

GVAR(flocks) = [true] call CBA_fnc_createNamespace;
publicVariable QGVAR(flocks);
[QGVAR(start), [], QGVAR(start)] call CBA_fnc_globalEventJIP;
