#include "..\script_component.hpp"

/*
* Author: Zorn
* Ends the storm: every effect fades out and is removed. Without a storm it only writes a log line on the server.
* Can be called on any machine.
*
* Arguments:
* 0: Duration of the transition in seconds, 0 for at once <NUMBER>
*
* Return Value:
* None
*
* Example:
* [600] call storm_core_fnc_stop
*
* Public: Yes
*/

// unscheduled: on the server the event is handled right here, and the loop must not run in the middle of it
[CBA_fnc_serverEvent, [QGVAR(stop), _this]] call CBA_fnc_directCall;

nil
