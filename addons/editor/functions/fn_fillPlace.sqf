#include "..\script_component.hpp"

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
* [_display] call storm_editor_fnc_fillPlace
*
* Public: No
*/

params [ ["_display", displayNull, [displayNull]] ];

if ( isNull _display ) exitWith {};

private _loading = isNil QGVAR(loading);
if ( _loading ) then { GVAR(loading) = true };

date params ["_year", "_month", "_day", "_hour", "_minute"];
private _pad = { [str _this, "0" + str _this] select (_this < 10) };
(_display displayCtrl IDC_EDITOR_DATE) ctrlSetText format ["%1-%2-%3", _year, _month call _pad, _day call _pad];
(_display displayCtrl IDC_EDITOR_TIME) sliderSetPosition (_hour + _minute / 60);
(_display displayCtrl IDC_EDITOR_TIME_TEXT) ctrlSetText format ["%1:%2", _hour call _pad, _minute call _pad];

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
[_display displayCtrl IDC_EDITOR_TIMES, "true" configClasses (configFile >> "CfgStorm_Editor" >> "Times"), LLSTRING(times_choose)] call _fnc_fill;
[_display displayCtrl IDC_EDITOR_WEATHERS, "true" configClasses (configFile >> "CfgStorm_Editor" >> "Weather"), LLSTRING(weather_choose)] call _fnc_fill;

private _spots = _display displayCtrl IDC_EDITOR_SPOTS;
lbClear _spots;
{ _spots lbAdd (_x select 0) } forEach ([] call FUNC(spots));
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
} forEach ([] call FUNC(terrains));

[_display] call FUNC(place);

if ( _loading ) then { GVAR(loading) = nil };
