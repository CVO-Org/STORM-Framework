#include "..\script_component.hpp"

/*
* Author: Zorn
* The storm list: which storm to play next, how fast, and what was said about it before.
* "Auto" plays storms one after the other: all of them, those without a rating, or the selected one and all below it, to go on
* with a round that was interrupted. "Change the rating" opens the rating without the storm.
* Below: speed, place and terrain, time of day and clouds, and the ratings as text for a GitHub issue (fn_export.sqf).
* Escape closes the list to look around, the scroll menu opens it again.
*
* Arguments:
* None
*
* Return Value:
* [action, index of the storm]. Action: "play", "autoAll", "autoOpen", "autoFrom", "edit", "end" or "close" <ARRAY>
*
* Example:
* (call storm_feedback_fnc_list) params ["_action", "_index"];
*
* Public: No
*/

#define ROW_H 0.045
#define GAP 0.008
#define LIST_ROWS 13
#define HOURS [7, 10, 14, 19, 23]

GVAR(listResult) = "";
createDialog QGVAR(list);
waitUntil { !isNull findDisplay 77101 };
private _display = findDisplay 77101;
_display displayAddEventHandler ["Unload", { if ( GVAR(listResult) isEqualTo "" ) then { GVAR(listResult) = "close" } }];

private _w = safeZoneW * 0.7;
private _h = 0.09 + (LIST_ROWS + 3) * (ROW_H + GAP);
private _x0 = safeZoneX + (safeZoneW - _w) / 2;
private _y0 = safeZoneY + (safeZoneH - _h) / 2;

private _fnc_ctrl = {
    params ["_class", "_cx", "_cy", "_cw", ["_text", ""], ["_ch", ROW_H]];
    private _ctrl = _display ctrlCreate [_class, -1];
    _ctrl ctrlSetPosition [_x0 + _cx * _w, _cy, _cw * _w, _ch];
    _ctrl ctrlCommit 0;
    if ( _text isNotEqualTo "" ) then { _ctrl ctrlSetText _text };
    _ctrl
};

private _background = ["RscText", 0, _y0, 1, "", _h] call _fnc_ctrl;
_background ctrlSetBackgroundColor [0.08, 0.08, 0.08, 0.92];

private _y = _y0 + 0.01;
private _open = { isNil { GVAR(ratings) get toLowerANSI (_x select 0) } } count GVAR(presets);
private _title = ["RscStructuredText", 0.02, _y, 0.96, "", 0.05] call _fnc_ctrl;
_title ctrlSetStructuredText parseText format [LLSTRING(list_title), count GVAR(presets), _open];
_y = _y + 0.05 + GAP;

// --- the storms with their last overall rating, and on the right what was said about the selected one
private _listH = LIST_ROWS * (ROW_H + GAP) - GAP;
private _details = ["RscStructuredText", 0.44, _y, 0.54, "", _listH] call _fnc_ctrl;
_details ctrlSetBackgroundColor [0, 0, 0, 0.4];
private _list = ["RscListBox", 0.02, _y, 0.4, "", _listH] call _fnc_ctrl;
_list setVariable [QGVAR(details), _details];
_list ctrlAddEventHandler ["LBSelChanged", {
    params ["_list", "_index"];
    if ( _index < 0 ) exitWith {};
    GVAR(listIndex) = _index;
    (_list getVariable QGVAR(details)) ctrlSetStructuredText ([GVAR(presets) select _index select 0] call FUNC(describe));
}];
_list ctrlAddEventHandler ["LBDblClick", { ["play"] call FUNC(listResult) }];
{
    _x params ["_name", "_displayName"];
    private _row = _list lbAdd _displayName;
    _list lbSetTooltip [_row, _name];
    private _rating = [_name] call FUNC(getRating);
    if ( count _rating > 0 ) then {
        private _overall = [_rating, "overall", -1] call FUNC(getValue);
        _list lbSetTextRight [_row, [str _overall + " / 5", "- / 5"] select (_overall < 0)];
        _list lbSetColor [_row, [0.6, 0.85, 0.6, 1]];
    };
} forEach GVAR(presets);
_y = _y + _listH + GAP * 2;

// --- how long until 100 %
["RscText", 0.02, _y, 0.1, LLSTRING(list_speed)] call _fnc_ctrl;
private _speed = ["RscCombo", 0.12, _y, 0.28] call _fnc_ctrl;
{ _speed lbAdd (_x select 0) } forEach GVAR(speeds);
_speed lbSetCurSel GVAR(speed);
_speed ctrlAddEventHandler ["LBSelChanged", { GVAR(speed) = (_this select 1) max 0 }];
// --- the place to start from
["RscText", 0.42, _y, 0.07, LLSTRING(dialog_place)] call _fnc_ctrl;
private _place = ["RscCombo", 0.49, _y, 0.19] call _fnc_ctrl;
{ _place lbAdd (_x select 3) } forEach GVAR(spots);
_place lbSetCurSel GVAR(viewIndex);
_place ctrlAddEventHandler ["LBSelChanged", { [(_this select 1) max 0] spawn FUNC(setView) }];
// --- the terrain, another one starts the scenario again there
["RscText", 0.7, _y, 0.08, LLSTRING(terrain)] call _fnc_ctrl;
private _terrain = ["RscCombo", 0.78, _y, 0.2] call _fnc_ctrl;
{
    _x params ["_world", "_terrainName"];
    private _row = _terrain lbAdd _terrainName;
    _terrain lbSetData [_row, _world];
    if ( _world == worldName ) then { _terrain lbSetCurSel _row };
} forEach ([] call EFUNC(editor,terrains));
_terrain ctrlAddEventHandler ["LBSelChanged", { [_this select 0] spawn FUNC(changeTerrain) }];
_y = _y + ROW_H + GAP;

// --- time of day and clouds. The game has no screen for mission parameters in singleplayer
["RscText", 0.02, _y, 0.1, LLSTRING(list_hour)] call _fnc_ctrl;
private _hour = ["RscCombo", 0.12, _y, 0.08] call _fnc_ctrl;
{ _hour lbAdd ((["", "0"] select (_x < 10)) + str _x + ":00") } forEach HOURS;
_hour lbSetCurSel (HOURS find GET_HOUR);
_hour ctrlAddEventHandler ["LBSelChanged", {
    uiNamespace setVariable [QGVAR(hour), HOURS select ((_this select 1) max 0)];
    call FUNC(setHour);
}];
private _clouds = ["RscCombo", 0.21, _y, 0.19] call _fnc_ctrl;
{ _clouds lbAdd _x } forEach [LLSTRING(list_clouds_mission), LLSTRING(list_clouds_storm)];
_clouds lbSetCurSel GET_CLOUDS;
_clouds ctrlAddEventHandler ["LBSelChanged", { uiNamespace setVariable [QGVAR(clouds), (_this select 1) max 0] }];

// --- the ratings as text for the developers
private _export = ["RscButton", 0.42, _y, 0.18, LLSTRING(list_export)] call _fnc_ctrl;
_export ctrlSetTooltip LLSTRING(list_export_desc);
_export setVariable [QGVAR(details), _details];
_export ctrlAddEventHandler ["ButtonClick", {
    private _isEmpty = ([] call FUNC(export)) isEqualTo "";
    private _message = if ( _isEmpty ) then { LLSTRING(list_noRatings) } else { format [LLSTRING(list_exported), count GVAR(ratings)] };
    ((_this select 0) getVariable QGVAR(details)) ctrlSetStructuredText composeText [text _message];
}];
private _github = ["RscButton", 0.61, _y, 0.18, LLSTRING(list_github)] call _fnc_ctrl;
// needs CfgCommands, see RscFeedback.hpp
_github ctrlSetURL "https://github.com/CVO-Org/STORM-Framework/issues/new?title=Storm%20ratings";
_github ctrlSetTooltip LLSTRING(list_github_desc);
private _reset = ["RscButton", 0.8, _y, 0.18, LLSTRING(list_reset)] call _fnc_ctrl;
_reset ctrlAddEventHandler ["ButtonClick", { _this call FUNC(reset) }];
_y = _y + ROW_H + GAP;

{
    _x params ["_action", "_column", "_cw", "_text"];
    private _button = ["RscButton", _column, _y, _cw, _text] call _fnc_ctrl;
    _button setVariable [QGVAR(action), _action];
    _button ctrlAddEventHandler ["ButtonClick", { [(_this select 0) getVariable QGVAR(action)] call FUNC(listResult) }];
} forEach [
    ["play", 0.02, 0.13, LLSTRING(list_play)],
    ["edit", 0.16, 0.17, LLSTRING(list_edit)],
    ["autoFrom", 0.34, 0.18, LLSTRING(list_autoFrom)],
    ["autoOpen", 0.53, 0.18, LLSTRING(list_autoOpen)],
    ["autoAll", 0.72, 0.13, LLSTRING(list_autoAll)],
    ["end", 0.86, 0.12, LLSTRING(list_end)]
];

_list lbSetCurSel GVAR(listIndex);
ctrlSetFocus _list;

if ( GVAR(selftest) ) then {
    // long enough to see it in a recording of the window
    uiSleep 3;
    [lbSize _list isEqualTo count GVAR(presets), "all storms are in the list"] call FUNC(selftestCheck);
    [_terrain lbData lbCurSel _terrain == worldName, format ["this terrain is chosen, of %1", lbSize _terrain]] call FUNC(selftestCheck);
    private _hourBefore = GET_HOUR;
    _hour lbSetCurSel 3;
    uiSleep 0.5;
    [date select 3 isEqualTo 19 && { GET_HOUR isEqualTo 19 }, "the list sets the time of day"] call FUNC(selftestCheck);
    _hour lbSetCurSel (HOURS find _hourBefore);
    ["https://github.com/CVO-Org/STORM-Framework/issues/new" in ctrlURL _github, format ["the button for GitHub has its address: %1, allowed: %2", ctrlURL _github, getArray (configFile >> "CfgCommands" >> "allowedHTMLLoadURIs")]] call FUNC(selftestCheck);
    ["autoAll"] call FUNC(listResult);
};

waitUntil { GVAR(listResult) isNotEqualTo "" };
[GVAR(listResult), GVAR(listIndex)]
