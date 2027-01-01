#include "..\script_component.hpp"

/*
* Author: Zorn
* Starts a storm or changes the running one. Storms cross-fade, and a request during a transition continues from the current intensity.
* Can be called on any machine. The server validates the request and writes a log line if it is rejected.
*
* Notes:
* - Modifiers are laid over the storm in the given order, so the last one wins where two change the same thing. One that can't be used is
*   skipped with a log line, the storm starts anyway.
* - Also possible in init.sqf and initServer.sqf: the storm starts as soon as the mission runs.
*
* Arguments:
* 0: Storm, not case-sensitive <STRING>
* 1: Duration of the transition in seconds, 0 for at once <NUMBER>
* 2: Intensity, 0..1. With 0 the storm ends, like with storm_core_fnc_stop <NUMBER>
* 3: Modifiers <ARRAY> (default: []). Each one is
*    - the name of a modifier of the storm <STRING>
*    - [name, coefficient], the coefficient from 0 to 1.5 is for the effects whose effect presets the modifier names <ARRAY>
*    - an unnamed modifier: property -> value, like in the config <HASHMAP>
*
* Return Value:
* None
*
* Example:
* ["Sandstorm", 600, 0.75] call storm_core_fnc_request
* ["Sandstorm", 600, 0.75, ["Red", ["Thunder", 0.5]]] call storm_core_fnc_request
* ["Sandstorm", 600, 0.75, ["Red", createHashMapFromArray [["fog_viewDistance", 60]]]] call storm_core_fnc_request
*
* Public: Yes
*/

// unscheduled: on the server the event is handled right here, and the loop must not run in the middle of it
[CBA_fnc_serverEvent, [QGVAR(request), _this]] call CBA_fnc_directCall;

nil
