/*
* Author: Zorn
* One step of the scenario on a client (scheduled), called by mptest_fnc_scenario on the server.
* Sends the result back as the missionNamespace variable named in argument 0. Always an array that isn't empty:
* the server reads [] as "no answer".
*
* Arguments:
* 0: Name of the answer variable <STRING>
* 1: Action: "ready", "tasks", "storm", "weather", "fog", "particles", "skills", "module", "presets", "lightning", "debris", "placement", "bursts",
*    "request", "stop", "windsteps" <STRING>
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

    // how the wind moves here, frame by frame, for some seconds (mptest_fnc_scenarioWindNet):
    // [frames, fps, changes, largest step m/s, mean step m/s, mean seconds between changes, longest seconds without a change]
    case "windsteps": {
        _arguments params [["_seconds", 10]];
        private _end = diag_tickTime + _seconds;
        private _last = wind;
        private _lastTime = diag_tickTime;
        private _frames = 0;
        private _steps = [];
        private _gaps = [];
        while { diag_tickTime < _end } do {
            private _frame = diag_frameNo;
            waitUntil { diag_frameNo > _frame };
            _frames = _frames + 1;
            private _now = wind;
            if ( _now isNotEqualTo _last ) then {
                _steps pushBack (_now vectorDistance _last);
                _gaps pushBack (diag_tickTime - _lastTime);
                _last = _now;
                _lastTime = diag_tickTime;
            };
        };
        _gaps pushBack (diag_tickTime - _lastTime);
        private _changes = count _steps;
        [
            _frames, round (_frames / _seconds), _changes,
            if ( _changes > 0 ) then { (selectMax _steps) toFixed 3 } else { "0" },
            if ( _changes > 0 ) then { ((_steps call BIS_fnc_arithmeticMean)) toFixed 3 } else { "0" },
            (_seconds / ((_changes max 1))) toFixed 3,
            (selectMax _gaps) toFixed 2
        ]
    };

    // [presets, sources, presets with the particles of the night, is it night, places that are too far away]
    case "particles": {
        _arguments params [["_night", false]];
        private _end = diag_tickTime + 45;
        waitUntil { uiSleep 0.25; (sunOrMoon < 0.5) isEqualTo _night || { diag_tickTime > _end } };
        // the effect looks at the time of day once per second
        uiSleep 3;

        private _entries = values (missionNamespace getVariable ["storm_core_particle_sources", createHashMap]);
        private _all = [];
        { _all append (_x select 2) } forEach _entries;
        // places that aren't free are far below the ground
        private _far = { (_x select 1) isNotEqualTo [] && { ((_x select 1) select 2) > -500 } && { (_x select 1) distance2D player > 100 } } count _all;
        [count _entries, { !isNull (_x select 0) } count _all, { _x param [3, false] } count _entries, sunOrMoon < 0.5, _far]
    };

    // the AI units of the skill scenario
    case "skills": { _arguments call mptest_fnc_skillClient };

    // the Zeus dialog of the storm module
    case "module": { _arguments call mptest_fnc_moduleClient };

    // effect presets from modules: names in the state, view distance of the fog preset, "general" of the skill preset, fog and skill factors now
    case "presets": {
        private _sent = keys ((missionNamespace getVariable ["storm_core_state", createHashMap]) getOrDefault ["presets", createHashMap]);
        _sent sort true;
        [
            _sent,
            (["CfgStorm_EffectPresets", "mptest_moduleFog"] call storm_core_fnc_loadClass) getOrDefault ["viewdistance", -1],
            (["CfgStorm_EffectPresets", "mptest_moduleSkill"] call storm_core_fnc_loadClass) getOrDefault ["general", -1],
            fogParams select 0,
            (missionNamespace getVariable ["storm_fx_skill_factors", []]) param [0, -1]
        ]
    };

    // strikes and damage on this client
    case "lightning": { _arguments call mptest_fnc_lightningClient };

    // what this client knows and shows of the birds
    case "birds": { _arguments call mptest_fnc_birdsClient };

    // falling objects and their damage on this client
    case "debris": { _arguments call mptest_fnc_debrisClient };

    // the places of the test type on this client
    case "placement": { call mptest_fnc_placementClient };

    // The setting of the particles here, [amount, adaptive]. With arguments the player sets the own values first
    case "particleSettings": {
        {
            _x params ["_setting", "_value"];
            [_setting, _value, 0, "client"] call CBA_settings_fnc_set;
        } forEach _arguments;
        // the change of a setting comes with an event
        uiSleep 1;
        [storm_core_particle_set_amount, storm_core_particle_set_adaptive]
    };

    // the bursts of the streamers or the plumes that start here within some seconds, and the time here: [[[key of the spot, number of the burst, CBA_missionTime], ...], CBA_missionTime]
    case "bursts": {
        _arguments params [["_seconds", 14], ["_type", "streamers"]];
        private _seen = createHashMap;
        private _end = diag_tickTime + _seconds;
        // those that blow already have started at a time nobody knows
        private _before = keys ((storm_core_placement_client getOrDefault [_type, createHashMap]) getOrDefault ["shown", createHashMap]);
        while { diag_tickTime < _end } do {
            isNil {
                private _shown = (storm_core_placement_client getOrDefault [_type, createHashMap]) getOrDefault ["shown", createHashMap];
                _before = _before select { _x in _shown };
                {
                    if ( _x in _before ) then { continue };
                    private _burst = _y select 0 select 0;
                    private _id = format ["%1|%2", _x, _burst];
                    if !( _id in _seen ) then { _seen set [_id, [_x, _burst, CBA_missionTime]] };
                } forEach _shown;
            };
            uiSleep 0.02;
        };
        [values _seen, CBA_missionTime]
    };

    // the public functions, called on this client
    case "request": { _arguments call storm_core_fnc_request; [true] };
    case "stop":    { _arguments call storm_core_fnc_stop;    [true] };

    default { [false, "unknown action " + _action] };
};

missionNamespace setVariable [_key, _result, 2];
