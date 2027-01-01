#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: validates a request and sends the new state. An invalid request changes nothing.
*
* Arguments:
* 0: Storm, not case-sensitive <STRING>
* 1: Duration in seconds <NUMBER>
* 2: Intensity, 0..1 <NUMBER>
* 3: Modifiers, see storm_core_fnc_request <ARRAY> (default: [])
*
* Return Value:
* Request accepted <BOOL>
*
* Example:
* ["Snowstorm", 600, 0.75] call storm_core_fnc_handleRequest
*
* Public: No
*/

params [ ["_name", ""], ["_duration", -1], ["_intensity", -1], ["_modifiers", []] ];

if !( _name isEqualType "" ) exitWith {
    WARNING_1("Request rejected: the storm has to be a string - got %1",_name);
    false
};

if !( [_duration] call FUNC(isValidDuration) ) exitWith {
    WARNING_2("Request for '%1' rejected: the duration has to be a number of seconds from 0 - got %2",_name,_duration);
    false
};

if ( !(_intensity isEqualType 0) || { !finite _intensity } || { _intensity < 0 } || { _intensity > 1 } ) exitWith {
    WARNING_2("Request for '%1' rejected: the intensity has to be a number from 0 to 1 - got %2",_name,_intensity);
    false
};

if !( _modifiers isEqualType [] ) exitWith {
    WARNING_2("Request for '%1' rejected: the modifiers have to be an array - got %2",_name,_modifiers);
    false
};

// before the slots: they are also empty for a mistyped name, and that must not end the running storm. Logs the reason itself
private _storm = ["CfgStorms", _name] call FUNC(getPreset);
if ( count _storm isEqualTo 0 ) exitWith { false };

private _slots = [_name, _modifiers] call FUNC(getStormSlots);
if ( count _slots isEqualTo 0 ) then {
    WARNING_1("Storm '%1' has no effect that can be used - a running storm fades out",_name);
};

[_storm get "classname", _duration, _intensity, _slots] call FUNC(sendState);

// the storm starts anyway, a dialog that asks first belongs to the modules
[_storm get "classname", _duration, _intensity, _slots] call FUNC(logWarnings);

true
