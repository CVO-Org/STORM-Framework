#include "..\script_component.hpp"

// seconds. The default of the game is too short for these texts
#define MESSAGE_TIME 12
// orange
#define MESSAGE_WARNING 2

/*
* Author: Zorn
* Editor: shows what may not work with the storm of a module, based on the start weather of the mission.
* The game also calls this when a module is moved. The message only comes back when something else has changed.
*
* Arguments:
* 0: Module <OBJECT>
*
* Return Value:
* None
*
* Example:
* [_logic] call storm_modules_fnc_edenWarn
*
* Public: No
*/

params ["_logic"];

private _fnc_get = {
    params ["_property", "_default"];
    (_logic get3DENAttribute _property) param [0, _default]
};

private _overcast = "Intel" get3DENMissionAttribute "IntelWeatherStart";
if ( isNil "_overcast" ) then { _overcast = 0 };

private _input = [
    [QGVAR(Storm_Action), ""]    call _fnc_get,
    [QGVAR(Storm_Preset), ""]    call _fnc_get,
    [QGVAR(Storm_Duration), 0]   call _fnc_get,
    [QGVAR(Storm_Intensity), 0]  call _fnc_get,
    _overcast
];

if ( (_logic getVariable [QGVAR(checked), []]) isEqualTo _input ) exitWith {};
_logic setVariable [QGVAR(checked), _input];

_input params ["_action", "_preset", "_duration", "_intensity"];
if ( _action isNotEqualTo "START" || { _preset isEqualTo "" } ) exitWith {};

private _warnings = [_preset, _duration, _intensity, _overcast] call EFUNC(core,getWarnings);
if ( _warnings isEqualTo [] ) exitWith {};

[([LLSTRING(warning_eden)] + _warnings) joinString "<br/>", MESSAGE_WARNING, MESSAGE_TIME] call BIS_fnc_3DENNotification;
