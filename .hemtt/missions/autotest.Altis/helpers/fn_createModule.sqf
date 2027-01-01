/*
* Author: Zorn
* Creates a storm module like Eden does at mission start: with its attributes as variables, and synchronised triggers.
*
* Arguments:
* 0: Action, storm, duration, intensity and names of the modifiers <STRING>, the last one is optional. [] for a module without attributes, like one from Zeus <ARRAY> (default: [])
* 1: Triggers <ARRAY> (default: [])
*
* Return Value:
* Module <OBJECT>
*
* Example:
* [["START", "fake_Sand", 5, 0.8]] call autotest_helper_fnc_createModule;
*
* Public: No
*/

params [ ["_attributes", [], [[]]], ["_triggers", [], [[]]] ];

private _logic = objNull;

// in one frame: the module framework goes on in the next one
isNil {
    _logic = (createGroup [sideLogic, true]) createUnit ["storm_modules_Storm", [0, 0, 0], [], 0, "NONE"];
    _logic setVariable ["BIS_fnc_initModules_disableAutoActivation", false, true];
    { _logic setVariable [["Action", "Preset", "Duration", "Intensity", "Modifiers", "ViewDistance"] select _forEachIndex, _x, true] } forEach _attributes;
    _logic synchronizeObjectsAdd _triggers;
};

_logic
