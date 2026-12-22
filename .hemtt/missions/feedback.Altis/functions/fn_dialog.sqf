/*
* Author: Zorn
* The rating dialog after a storm. The storm keeps running behind it at the intensity it reached.
*   overall rating 0..5, from which step it was too much, then per effect type a rating 0..5, too weak / fits / too strong
*   and a short note, and at the end a free text.
* "-" everywhere means: no answer. Escape doesn't close it, one of the buttons does.
*
* Arguments:
* 0: Storm preset <STRING>
* 1: Its display name <STRING>
*
* Return Value:
* "save", "repeat", "skip" or "quit" <STRING>
*
* Example:
* ["storm_presets_Sandstorm", "Sandstorm"] call feedback_fnc_dialog;
*
* Public: No
*/

#define ROW_H 0.045
#define GAP 0.008

params ["_name", "_displayName"];

private _effects = [_name] call feedback_fnc_effects;
feedback_dialogResult = "";
feedback_dialogData = createHashMap;
feedback_dialogInfo = [_name, _displayName, _effects, feedback_status getOrDefault ["level", 1]];

createDialog "feedback_dialog";
waitUntil { !isNull findDisplay 77100 };
private _display = findDisplay 77100;

// Escape would close the dialog without an answer
_display displayAddEventHandler ["KeyDown", { (_this select 1) isEqualTo 1 }];

// --- layout: 4 rows on top, one per effect, a header, the free text and the buttons
private _rows = 6 + count _effects;
private _w = safeZoneW * 0.62;
private _h = 0.06 + _rows * (ROW_H + GAP) + 0.02;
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
private _fnc_combo = {
    params ["_cx", "_cy", "_cw", "_entries"];
    private _ctrl = ["RscCombo", _cx, _cy, _cw] call _fnc_ctrl;
    { _ctrl lbAdd _x } forEach _entries;
    _ctrl lbSetCurSel 0;
    _ctrl
};

private _ratings = ["-", "0", "1", "2", "3", "4", "5"];
private _impressions = ["-", localize "STR_feedback_weak", localize "STR_feedback_fits", localize "STR_feedback_strong"];

private _background = ["RscText", 0, _y0, 1, "", _h] call _fnc_ctrl;
_background ctrlSetBackgroundColor [0.08, 0.08, 0.08, 0.92];

private _y = _y0 + 0.01;
private _title = ["RscStructuredText", 0.02, _y, 0.96, "", 0.05] call _fnc_ctrl;
_title ctrlSetStructuredText parseText format [localize "STR_feedback_dialog_title",
    _displayName, _name, round ((feedback_dialogInfo select 3) * 100), feedback_status get "index", feedback_status get "total"];
_y = _y + 0.05 + GAP;

["RscText", 0.02, _y, 0.3, localize "STR_feedback_dialog_overall"] call _fnc_ctrl;
private _overall = [0.33, _y, 0.12, _ratings] call _fnc_combo;
["RscText", 0.5, _y, 0.3, localize "STR_feedback_dialog_tooMuch"] call _fnc_ctrl;
private _tooMuch = [0.8, _y, 0.18, ["-", localize "STR_feedback_never", "20 %", "40 %", "60 %", "80 %", "100 %"]] call _fnc_combo;
_y = _y + ROW_H + GAP * 2;

{
    _x params ["_column", "_cw", "_text"];
    private _ctrl = ["RscText", _column, _y, _cw, _text] call _fnc_ctrl;
    _ctrl ctrlSetTextColor [1, 0.7, 0, 1];
} forEach [
    [0.02, 0.29, localize "STR_feedback_dialog_effect"],
    [0.33, 0.12, localize "STR_feedback_dialog_rating"],
    [0.47, 0.18, localize "STR_feedback_dialog_impression"],
    [0.67, 0.31, localize "STR_feedback_dialog_note"]
];
_y = _y + ROW_H + GAP;

private _effectCtrls = _effects apply {
    _x params ["_effect", "_text"];
    ["RscText", 0.02, _y, 0.29, _text] call _fnc_ctrl;
    private _row = [
        _effect,
        [0.33, _y, 0.12, _ratings] call _fnc_combo,
        [0.47, _y, 0.18, _impressions] call _fnc_combo,
        ["RscEdit", 0.67, _y, 0.31] call _fnc_ctrl
    ];
    _y = _y + ROW_H + GAP;
    _row
};

_y = _y + GAP;
["RscText", 0.02, _y, 0.29, localize "STR_feedback_dialog_notes"] call _fnc_ctrl;
private _notes = ["RscEdit", 0.33, _y, 0.65] call _fnc_ctrl;
_y = _y + ROW_H + GAP * 3;

{
    _x params ["_action", "_column", "_cw"];
    private _button = ["RscButton", _column, _y, _cw, localize ("STR_feedback_button_" + _action)] call _fnc_ctrl;
    _button setVariable ["feedback_action", _action];
    _button ctrlAddEventHandler ["ButtonClick", { [(_this select 0) getVariable "feedback_action"] call feedback_fnc_dialogResult }];
} forEach [ ["save", 0.02, 0.3], ["repeat", 0.36, 0.2], ["skip", 0.6, 0.18], ["quit", 0.82, 0.16] ];

feedback_dialogCtrls = createHashMapFromArray [
    ["overall", _overall], ["tooMuch", _tooMuch], ["effects", _effectCtrls], ["notes", _notes]
];

// self test: fill in every field and press save
if ( feedback_selftest ) then {
    uiSleep 1;
    _overall lbSetCurSel 4;
    _tooMuch lbSetCurSel 5;
    {
        _x params ["", "_rating", "_impression", "_note"];
        _rating lbSetCurSel 5;
        _impression lbSetCurSel 2;
        _note ctrlSetText "self test, ""quoted"" | piped";
    } forEach _effectCtrls;
    // long enough to see whether the RPT cuts long lines
    private _long = "self test: ä ö ü ß.";
    for "_i" from 1 to 80 do { _long = _long + " 0123456789" };
    _notes ctrlSetText _long;
    ["save"] call feedback_fnc_dialogResult;
};

waitUntil { feedback_dialogResult isNotEqualTo "" };
if ( feedback_dialogResult isEqualTo "save" ) then { [_name] call feedback_fnc_save };
feedback_dialogResult
