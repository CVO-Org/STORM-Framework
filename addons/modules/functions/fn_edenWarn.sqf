#include "..\script_component.hpp"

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

private _overcast = "Intel" get3DENMissionAttribute "IntelWeatherStart";
if ( isNil "_overcast" ) then { _overcast = 0 };

(["fog", "viewDistance", LLSTRING(value_ViewDistance), [_logic, "ViewDistance", ""] call FUNC(readAttribute)] call FUNC(readNumber)) params ["_viewDistance", "_problem"];

private _input = [
    [_logic, "Action", ""]   call FUNC(readAttribute),
    [_logic, "Preset", ""]   call FUNC(readAttribute),
    [_logic, "Duration", 0]  call FUNC(readAttribute),
    [_logic, "Intensity", 0] call FUNC(readAttribute),
    [
        ([_logic, "Modifiers", ""] call FUNC(readAttribute)) splitString ", ",
        STORM_EFFECTS apply { [_logic, _x select 0, ""] call FUNC(readAttribute) },
        _viewDistance
    ] call FUNC(joinModifiers),
    _overcast,
    _problem
];

if ( (_logic getVariable [QGVAR(checked), []]) isEqualTo _input ) exitWith {};
_logic setVariable [QGVAR(checked), _input];

_input params ["_action", "_preset", "_duration", "_intensity", "_modifiers"];
if ( _action isNotEqualTo "START" || { _preset isEqualTo "" } ) exitWith {};

[] call FUNC(addPresets);
private _warnings = [_preset, _duration, _intensity, _overcast, _modifiers] call EFUNC(core,getWarnings);
if ( _warnings isNotEqualTo [] ) then { _warnings = [LLSTRING(warning_eden)] + _warnings };
if ( _problem isNotEqualTo "" ) then { _warnings = [_problem] + _warnings };
if ( _warnings isEqualTo [] ) exitWith {};

[_warnings joinString "<br/>", MESSAGE_WARNING, MESSAGE_TIME] call BIS_fnc_3DENNotification;
