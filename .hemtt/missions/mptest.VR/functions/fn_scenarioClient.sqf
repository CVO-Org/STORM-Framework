/*
* Author: Zorn
* One step of the scenario on a client (scheduled), called by mptest_fnc_scenario on the server.
* Sends the result back as the missionNamespace variable named in argument 0. Always an array that isn't empty:
* the server reads [] as "no answer".
*
* Arguments:
* 0: Name of the answer variable <STRING>
* 1: Action: "ready", "tasks", "storm", "weather", "fog", "skills", "module", "lightning", "request", "stop" <STRING>
* 2: Arguments of the action <ARRAY>
*
* Return Value:
* None
*
* Example:
* ["mptest_answer_1", "tasks", []] remoteExec ["mptest_fnc_scenarioClient", _unit];
*
* Public: No
*/

params [ ["_key", "", [""]], ["_action", "", [""]], ["_arguments", [], [[]]] ];

if ( !hasInterface || { !canSuspend } ) exitWith {};

private _result = switch ( _action ) do {

    // [start checks done, joined in progress, fps]
    case "ready": {
        private _end = diag_tickTime + 60;
        waitUntil { uiSleep 0.25; (missionNamespace getVariable ["mptest_checksDone", false]) || { diag_tickTime > _end } };
        [missionNamespace getVariable ["mptest_checksDone", false], didJIP, round diag_fps]
    };

    // the player tasks as the game shows them here: [[[test id, state], ...]]
    case "tasks": {
        [ (keys mptest_tasks) apply { [_x, toUpper taskState (mptest_tasks get _x)] } ]
    };

    // what this client knows about the storm, see mptest_fnc_stormSnapshot
    case "storm": { call mptest_fnc_stormSnapshot };

    // the weather of this client, see mptest_fnc_weatherSnapshot
    case "weather": { call mptest_fnc_weatherSnapshot };
    case "fog":     { [fogParams] };

    // the AI units of the skill scenario
    case "skills": { _arguments call mptest_fnc_skillClient };

    // the Zeus dialog of the storm module
    case "module": { _arguments call mptest_fnc_moduleClient };

    // strikes and damage on this client
    case "lightning": { _arguments call mptest_fnc_lightningClient };

    // the public functions, called on this client
    case "request": { _arguments call storm_core_fnc_request; [true] };
    case "stop":    { _arguments call storm_core_fnc_stop;    [true] };

    default { [false, "unknown action " + _action] };
};

missionNamespace setVariable [_key, _result, 2];
