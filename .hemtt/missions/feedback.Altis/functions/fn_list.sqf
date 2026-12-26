/*
* Author: Zorn
* The storm list: which storm to play next, how fast, and what was said about it before.
* "Auto" plays storms one after the other: all of them, those without a rating, or the selected one and all below it, to go on
* with a round that was interrupted. "Change the rating" opens the rating without the storm.
* Escape closes the list to look around, the scroll menu opens it again.
*
* Arguments:
* None
*
* Return Value:
* [action, index of the storm]. Action: "play", "autoAll", "autoOpen", "autoFrom", "edit", "end" or "close" <ARRAY>
*
* Example:
* (call feedback_fnc_list) params ["_action", "_index"];
*
* Public: No
*/

#define ROW_H 0.045
#define GAP 0.008
#define LIST_ROWS 14

feedback_listResult = "";
createDialog "feedback_list";
waitUntil { !isNull findDisplay 77101 };
private _display = findDisplay 77101;
_display displayAddEventHandler ["Unload", { if ( feedback_listResult isEqualTo "" ) then { feedback_listResult = "close" } }];

private _w = safeZoneW * 0.7;
private _h = 0.09 + (LIST_ROWS + 2) * (ROW_H + GAP);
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
private _open = { isNil { feedback_ratings get toLowerANSI (_x select 0) } } count feedback_presets;
private _title = ["RscStructuredText", 0.02, _y, 0.96, "", 0.05] call _fnc_ctrl;
_title ctrlSetStructuredText parseText format [localize "STR_feedback_list_title", count feedback_presets, _open];
_y = _y + 0.05 + GAP;

// --- the storms with their last overall rating, and on the right what was said about the selected one
private _listH = LIST_ROWS * (ROW_H + GAP) - GAP;
private _details = ["RscStructuredText", 0.44, _y, 0.54, "", _listH] call _fnc_ctrl;
_details ctrlSetBackgroundColor [0, 0, 0, 0.4];
private _list = ["RscListBox", 0.02, _y, 0.4, "", _listH] call _fnc_ctrl;
_list setVariable ["feedback_details", _details];
_list ctrlAddEventHandler ["LBSelChanged", {
    params ["_list", "_index"];
    if ( _index < 0 ) exitWith {};
    feedback_listIndex = _index;
    (_list getVariable "feedback_details") ctrlSetStructuredText ([feedback_presets select _index select 0] call feedback_fnc_describe);
}];
_list ctrlAddEventHandler ["LBDblClick", { ["play"] call feedback_fnc_listResult }];
{
    _x params ["_name", "_displayName"];
    private _row = _list lbAdd _displayName;
    _list lbSetTooltip [_row, _name];
    private _rating = [_name] call feedback_fnc_getRating;
    if ( count _rating > 0 ) then {
        private _overall = [_rating, "overall", -1] call feedback_fnc_getValue;
        _list lbSetTextRight [_row, [str _overall + " / 5", "- / 5"] select (_overall < 0)];
        _list lbSetColor [_row, [0.6, 0.85, 0.6, 1]];
    };
} forEach feedback_presets;
_y = _y + _listH + GAP * 2;

// --- how long until 100 %
["RscText", 0.02, _y, 0.12, localize "STR_feedback_list_speed"] call _fnc_ctrl;
private _speed = ["RscCombo", 0.14, _y, 0.28] call _fnc_ctrl;
{ _speed lbAdd localize ("STR_feedback_speed_" + (_x select 0)) } forEach feedback_speeds;
_speed lbSetCurSel feedback_speed;
_speed ctrlAddEventHandler ["LBSelChanged", { feedback_speed = (_this select 1) max 0 }];
// --- the place to start from
["RscText", 0.44, _y, 0.1, localize "STR_feedback_dialog_place"] call _fnc_ctrl;
private _place = ["RscCombo", 0.54, _y, 0.22] call _fnc_ctrl;
{ _place lbAdd localize ("STR_feedback_place_" + (_x select 0)) } forEach feedback_spots;
_place lbSetCurSel feedback_viewIndex;
_place ctrlAddEventHandler ["LBSelChanged", { [(_this select 1) max 0] spawn feedback_fnc_setView }];
private _reset = ["RscButton", 0.78, _y, 0.2, localize "STR_feedback_list_reset"] call _fnc_ctrl;
_reset ctrlAddEventHandler ["ButtonClick", { _this call feedback_fnc_reset }];
_y = _y + ROW_H + GAP;

{
    _x params ["_action", "_column", "_cw"];
    private _button = ["RscButton", _column, _y, _cw, localize ("STR_feedback_list_" + _action)] call _fnc_ctrl;
    _button setVariable ["feedback_action", _action];
    _button ctrlAddEventHandler ["ButtonClick", { [(_this select 0) getVariable "feedback_action"] call feedback_fnc_listResult }];
} forEach [ ["play", 0.02, 0.13], ["edit", 0.16, 0.17], ["autoFrom", 0.34, 0.18], ["autoOpen", 0.53, 0.18], ["autoAll", 0.72, 0.13], ["end", 0.86, 0.12] ];

_list lbSetCurSel feedback_listIndex;
ctrlSetFocus _list;

if ( feedback_selftest ) then {
    uiSleep 1;
    [lbSize _list isEqualTo count feedback_presets, "all storms are in the list"] call feedback_fnc_selftestCheck;
    ["autoAll"] call feedback_fnc_listResult;
};

waitUntil { feedback_listResult isNotEqualTo "" };
[feedback_listResult, feedback_listIndex]
