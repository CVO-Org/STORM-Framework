#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Sends the storm of the dialog, or stops it.
*
* Notes:
* - "start" uses the duration of the dialog, to test transitions and cross-fades.
* - "apply" and "live" use a short transition (LIVE_DURATION), to see a change at once.
* - "stop" ends the storm within the duration of the dialog.
* - The storm is the base storm if nothing differs from it, otherwise a storm preset with the changes, see
*   storm_dev_fnc_editor_buildStorm.
*
* Arguments:
* 0: "start", "apply", "live" or "stop" <STRING>
*
* Return Value:
* Request was sent <BOOL>
*
* Example:
* ["start"] call storm_dev_fnc_editor_request
*
* Public: No
*/

params [ ["_mode", "", [""]] ];

// a change that still waits for Live is part of this request
GVAR(editor_liveToken) = -1;

private _settings = uiNamespace getVariable [EDITOR_SETTINGS, createHashMap];
private _duration = _settings getOrDefault ["duration", 60];

if ( _mode == "stop" ) exitWith {
    GVAR(editor_running) = nil;
    [_duration] call EFUNC(core,stop);
    true
};

if ( _mode in ["apply", "live"] ) then { _duration = LIVE_DURATION };

// the request itself gives no answer, the server checks it. A storm that is gone would only leave a log line there
if ( count (["CfgStorm_Presets", _settings getOrDefault ["base", ""]] call EFUNC(core,getPreset)) isEqualTo 0 ) exitWith { false };
// a changed storm is added on the server. The editor is for singleplayer, on a client it can only start the base storm
if ( !isServer ) exitWith {
    hint LLSTRING(editor_serverOnly);
    [_settings getOrDefault ["base", ""], _duration, _settings getOrDefault ["intensity", 0.75]] call EFUNC(core,request);
    GVAR(editor_running) = true;
    true
};
private _storm = [] call FUNC(editor_buildStorm);
if ( _storm isEqualTo "" ) exitWith { false };

[_storm, _duration, _settings getOrDefault ["intensity", 0.75]] call EFUNC(core,request);
GVAR(editor_running) = true;
true
