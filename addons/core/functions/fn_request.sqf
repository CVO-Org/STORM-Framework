#include "..\script_component.hpp"

/*
* Author: Zorn
* Starts a storm or changes the running one. Presets cross-fade, and a request during a transition continues from the current intensity.
* Can be called on any machine. The server validates the request and writes a log line if it is rejected.
*
* Arguments:
* 0: Storm preset, not case-sensitive <STRING>
* 1: Duration of the transition in seconds, 0 for at once <NUMBER>
* 2: Intensity, 0..1. With 0 the storm ends, like with storm_core_fnc_stop <NUMBER>
*
* Return Value:
* None
*
* Example:
* ["storm_presets_SnowStorm", 600, 0.75] call storm_core_fnc_request
*
* Public: Yes
*/

// unscheduled: on the server the event is handled right here, and the loop must not run in the middle of it
[CBA_fnc_serverEvent, [QGVAR(request), _this]] call CBA_fnc_directCall;

nil
