#include "..\script_component.hpp"

/*
* Author: Zorn
* Function of the storm module, for Eden and Zeus. Called by the module framework of the game.
*
* - Mission: the server sends the request of a module from Eden, at mission start or when its triggers are active.
* - Editor: shows the warnings.
* - Zeus: does nothing, the dialog of the module sends the request (storm_modules_fnc_zeusLoad).
*
* Arguments:
* 0: Mode, "init" in the mission, others in the editor <STRING>
* 1: Arguments of the mode. For "init": module, activated, placed by Zeus <ARRAY>
*
* Return Value:
* None
*
* Example:
* ["init", [_logic, true, false]] call storm_modules_fnc_moduleStorm
*
* Public: No
*/

params [ ["_mode", "", [""]], ["_input", [], [[]]] ];
_input params [ ["_logic", objNull, [objNull]], ["_activated", true, [true]], ["_placedByZeus", false, [true]] ];

if ( _mode == "attributesChanged3DEN" ) exitWith { [_logic] call FUNC(edenWarn) };

// false: a trigger isn't active any more. The storm goes on, another module can end it
if ( _mode != "init" || { is3DEN } || { !isServer } || { !_activated } || { _placedByZeus } ) exitWith {};

// only modules from Eden have attributes
private _action = _logic getVariable ["Action", ""];
if ( _action isEqualTo "" ) exitWith {};

(["fog", "viewDistance", LLSTRING(value_ViewDistance), _logic getVariable ["ViewDistance", ""]] call FUNC(readNumber)) params ["_viewDistance", "_problem"];
if ( _problem isNotEqualTo "" ) then { WARNING_1("Storm module: %1",_problem) };

private _request = [
    _action isEqualTo "STOP",
    _logic getVariable ["Preset", ""],
    _logic getVariable ["Duration", 0],
    _logic getVariable ["Intensity", 1],
    [
        (_logic getVariable ["Modifiers", ""]) splitString ", ",
        STORM_EFFECTS apply { _logic getVariable [_x select 0, ""] },
        _viewDistance
    ] call FUNC(joinModifiers)
];

// Modules run while the mission is still loading. The effects need the weather the mission really starts with
[{ CBA_missionTime > 0 }, {
    // the modules of the effect presets may run later than this one
    [] call FUNC(addPresets);
    _this call FUNC(send);
}, _request] call CBA_fnc_waitUntilAndExecute;
