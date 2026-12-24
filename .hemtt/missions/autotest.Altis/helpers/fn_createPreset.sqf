/*
* Author: Zorn
* Creates a module for an effect preset like Eden does at mission start, with its attributes as variables.
*
* Arguments:
* 0: "Weather", "Fog" or "AiSkill" <STRING>
* 1: Attributes: [class name, text] <ARRAY>
*
* Return Value:
* Module <OBJECT>
*
* Example:
* ["Fog", [["Name", "myFog"], ["Density", "0.4"]]] call autotest_helper_fnc_createPreset;
*
* Public: No
*/

params ["_type", "_attributes"];

private _logic = objNull;

// in one frame: the module framework goes on in the next one
isNil {
    _logic = (createGroup [sideLogic, true]) createUnit ["storm_modules_Preset_" + _type, [0, 0, 0], [], 0, "NONE"];
    _logic setVariable ["BIS_fnc_initModules_disableAutoActivation", false, true];
    { _logic setVariable [_x select 0, _x select 1, true] } forEach _attributes;
};

_logic
