#include "..\script_component.hpp"

/*
* Author: Zorn
* Actions of the area for time, place and weather.
*
* Notes:
* - Date and time use setDate, never skipTime: skipTime lets the engine simulate the weather of the skipped hours and jumps the
*   clouds, setDate changes neither weather nor storm. See "Dialog" in extras\design\DESIGN.md.
* - The weather before the storm can only change while no storm runs: during one STORM sets the weather itself.
* - Called with a display, it only shows date, time and weather. Lists and choices stay as they are.
*
* Arguments:
* 0: Action: "date" (text YYYY-MM-DD), "time" (hours), "times" (class of a quick pick), "teleport", "weatherApply",
*    "weatherTake", "weatherReset" <STRING>, or the dialog <DISPLAY>
* 1: Value <ANY>
*
* Return Value:
* Action was done <BOOL>
*
* Example:
* ["time", 18.5] call storm_editor_fnc_place
*
* Public: No
*/

params [ ["_action", "", ["", displayNull]], ["_value", ""] ];

private _fnc_showWeather = {
    private _display = findDisplay IDD_EDITOR;
    if ( isNull _display ) exitWith {};
    date params ["_year", "_month", "_day", "_hour", "_minute"];
    private _pad = { [str _this, "0" + str _this] select (_this < 10) };
    (_display displayCtrl IDC_EDITOR_DATE) ctrlSetText format ["%1-%2-%3", _year, _month call _pad, _day call _pad];
    (_display displayCtrl IDC_EDITOR_TIME_TEXT) ctrlSetText format ["%1:%2", _hour call _pad, _minute call _pad];
    // the slider raises its event when it is set
    private _loading = isNil QGVAR(loading);
    if ( _loading ) then { GVAR(loading) = true };
    (_display displayCtrl IDC_EDITOR_TIME) sliderSetPosition (_hour + _minute / 60);
    if ( _loading ) then { GVAR(loading) = nil };
    private _text = format [LLSTRING(weather_now), round (overcast * 100), round (rain * 100), round (fog * 100), round (vectorMagnitude (wind select [0, 2])), "%"];
    (_display displayCtrl IDC_EDITOR_WEATHER_TEXT) ctrlSetStructuredText parseText _text;
};
if ( _action isEqualType displayNull ) exitWith { call _fnc_showWeather; true };
if ( !isNil QGVAR(loading) ) exitWith { false };

private _display = findDisplay IDD_EDITOR;
private _settings = uiNamespace getVariable [EDITOR_SETTINGS, createHashMap];

private _fnc_setTime = {
    params ["_hours"];
    private _hour = floor _hours;
    private _minute = round ((_hours - _hour) * 60);
    date params ["_year", "_month", "_day"];
    setDate [_year, _month, _day, _hour min 23, (_minute min 59) max 0];
    call _fnc_showWeather;
};
private _fnc_setWeather = {
    params ["_overcast", "_rain", "_fog", "_wind"];
    0 setOvercast _overcast;
    0 setRain _rain;
    0 setFog _fog;
    setWind [_wind select 0, _wind select 1, true];
    forceWeatherChange;
    // a storm that starts soon after the last one would keep the weather from before that one, see storm_fx_weather_fnc_takeBaseline
    missionNamespace setVariable ["storm_fx_weather_baseline", nil];
    call _fnc_showWeather;
};
private _stormRuns = { !isNil QEGVAR(core,state) };

switch ( _action ) do {
    case "date": {
        private _parts = (trim _value) splitString "-";
        private _numbers = _parts apply { parseNumber _x };
        private _fits = count _parts isEqualTo 3 && { (trim _value) regexMatch "[0-9]{4}-[0-9]{1,2}-[0-9]{1,2}" }
            && { (_numbers select 1) in [1,2,3,4,5,6,7,8,9,10,11,12] } && { (_numbers select 2) >= 1 } && { (_numbers select 2) <= 31 };
        if ( _fits ) then {
            date params ["", "", "", "_hour", "_minute"];
            setDate [_numbers select 0, _numbers select 1, _numbers select 2, _hour, _minute];
        };
        // shows the date again, also the old one after a wrong text
        call _fnc_showWeather;
        _fits
    };
    case "time": {
        if !( _value isEqualType 0 && { _value >= 0 } && { _value < 24 } ) exitWith { false };
        [_value] call _fnc_setTime;
        true
    };
    case "times": {
        if ( _value isEqualTo "" ) exitWith { false };
        private _class = configFile >> "CfgStorm_Editor" >> "Times" >> _value;
        if ( !isClass _class ) exitWith { false };
        [getNumber (_class >> "time")] call _fnc_setTime;
        true
    };
    case "teleport": {
        private _spots = [] call FUNC(spots);
        private _index = [lbCurSel (_display displayCtrl IDC_EDITOR_SPOTS), _value] select (_value isEqualType 0);
        if ( _index < 0 || { _index >= count _spots } ) exitWith { false };
        (_spots select _index) params ["", "_position", "_direction"];
        // the spots are a place to start from: a free place near it, not in the water
        private _free = _position findEmptyPosition [0, 30, typeOf vehicle player];
        if ( _free isNotEqualTo [] ) then { _position = [_free select 0, _free select 1, _position select 2] };
        if ( surfaceIsWater _position ) exitWith { hint LLSTRING(mapClick_water); false };
        // a click on the map that is still waiting would move the player again
        if ( !isNil QGVAR(mapClick) ) then { removeMissionEventHandler ["MapSingleClick", GVAR(mapClick)]; GVAR(mapClick) = nil };
        (vehicle player) setPosATL _position;
        (vehicle player) setDir _direction;
        true
    };
    case "weatherApply": {
        if ( call _stormRuns ) exitWith { hint LLSTRING(weather_storm); false };
        private _list = _display displayCtrl IDC_EDITOR_WEATHERS;
        private _name = if ( _value isEqualTo "" ) then { _list lbData lbCurSel _list } else { _value };
        private _class = configFile >> "CfgStorm_Editor" >> "Weather" >> _name;
        if ( !isClass _class ) exitWith { false };
        private _fog = getArray (_class >> "fog");
        private _wind = getArray (_class >> "wind");
        [getNumber (_class >> "overcast"), getNumber (_class >> "rain"), [[0, 0, 0], _fog] select (count _fog isEqualTo 3), [[0, 0], _wind] select (count _wind isEqualTo 2)] call _fnc_setWeather;
        true
    };
    case "weatherTake": {
        if ( call _stormRuns ) exitWith { hint LLSTRING(weather_storm); false };
        _settings set ["weather", [overcast, rain, fogParams, wind select [0, 2]]];
        hint LLSTRING(weather_taken);
        true
    };
    case "weatherReset": {
        if ( call _stormRuns ) exitWith { hint LLSTRING(weather_storm); false };
        (_settings getOrDefault ["weather", [overcast, rain, fogParams, wind select [0, 2]]]) call _fnc_setWeather;
        true
    };
    default { false };
}
