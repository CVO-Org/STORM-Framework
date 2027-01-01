#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Fills the area for time, place and weather: date, time, quick picks, spots of this terrain and weather templates.
*
* Arguments:
* 0: Dialog <DISPLAY>
*
* Return Value:
* None
*
* Example:
* [_display] call storm_dev_fnc_editor_fillPlace
*
* Public: No
*/

params [ ["_display", displayNull, [displayNull]] ];

if ( isNull _display ) exitWith {};

private _loading = isNil QGVAR(editor_loading);
if ( _loading ) then { GVAR(editor_loading) = true };

private _fnc_fill = {
    params ["_control", "_classes", "_none"];
    lbClear _control;
    _control lbSetData [_control lbAdd _none, ""];
    {
        private _name = getText (_x >> "displayName");
        _control lbSetData [_control lbAdd ([configName _x, _name] select (_name isNotEqualTo "")), configName _x];
    } forEach _classes;
    _control lbSetCurSel 0;
};
[_display displayCtrl IDC_EDITOR_TIMES, "true" configClasses (configFile >> "CfgStorm_Editor" >> "Times"), LLSTRING(editor_times_choose)] call _fnc_fill;
[_display displayCtrl IDC_EDITOR_WEATHERS, "true" configClasses (configFile >> "CfgStorm_Editor" >> "Weather"), LLSTRING(editor_weather_choose)] call _fnc_fill;

private _spots = _display displayCtrl IDC_EDITOR_SPOTS;
lbClear _spots;
{ _spots lbAdd (_x select 0) } forEach ([] call FUNC(editor_spots));
_spots lbSetCurSel 0;
(_display displayCtrl IDC_EDITOR_TELEPORT) ctrlEnable (lbSize _spots > 0);

private _terrains = _display displayCtrl IDC_EDITOR_TERRAINS;
lbClear _terrains;
{
    _x params ["_world", "_name"];
    private _index = _terrains lbAdd _name;
    _terrains lbSetData [_index, _world];
    _terrains lbSetTooltip [_index, _world];
    if ( _world == worldName ) then { _terrains lbSetCurSel _index };
} forEach ([] call FUNC(editor_terrains));

// date, time and weather
[_display] call FUNC(editor_place);

if ( _loading ) then { GVAR(editor_loading) = nil };
