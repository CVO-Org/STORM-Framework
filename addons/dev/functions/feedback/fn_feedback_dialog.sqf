#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The rating dialog after a storm. The storm keeps running behind it at the intensity it reached.
*   overall rating 1..5, from which step it was too much, then per effect type a rating 1..5, too weak / fits / too strong
*   and a short note, and at the end a note about how the storm begins and a free text.
* The buttons on top change the intensity of the storm behind the dialog and the place, to compare them.
* It is a display and not a dialog, so the player can walk while it is open. The title moves it, "Look around" closes it for a
* while and keeps the answers, the scroll menu opens it again.
* It opens with the answers of the last rating of this storm.
* "-" everywhere means: no answer. Escape doesn't close it, one of the buttons does.
*
* Arguments:
* 0: Storm preset <STRING>
* 1: Its display name <STRING>
* 2: Only change the last rating, without the storm <BOOL> (default: false)
*
* Return Value:
* "save", "repeat", "skip" or "quit" <STRING>
*
* Example:
* ["storm_presets_Sandstorm", "Sandstorm"] call storm_dev_fnc_feedback_dialog;
*
* Public: No
*/

#define GAP 0.008

params ["_name", "_displayName", ["_edit", false]];

// after "Look around" with the answers given so far
private _last = if ( isNil QGVAR(feedback_draft) ) then { [_name] call FUNC(feedback_getRating) } else { GVAR(feedback_draft) };
private _level = if ( _edit ) then { [_last, "level", 1] call FUNC(feedback_getValue) } else { GVAR(feedback_status) getOrDefault ["level", 1] };
private _effects = [_name] call FUNC(feedback_effects);
GVAR(feedback_dialogResult) = "";
GVAR(feedback_dialogData) = createHashMap;
GVAR(feedback_dialogInfo) = [_name, _displayName, _effects, _level max ([[_last, "reached", 0] call FUNC(feedback_getValue), 0] select _edit)];
GVAR(feedback_draft) = nil;

(findDisplay 46) createDisplay QGVAR(feedback_dialog);
waitUntil { !isNull findDisplay 77100 };
private _display = findDisplay 77100;

_display displayAddEventHandler ["Unload", { if ( GVAR(feedback_dialogResult) isEqualTo "" ) then { GVAR(feedback_dialogResult) = "quit" } }];
// Escape would close the dialog without an answer
_display displayAddEventHandler ["KeyDown", { (_this select 1) isEqualTo 1 }];

// --- layout: 4 rows on top, one per effect, a header, two texts and the buttons
// two more for the intensity and the place, which need the storm
private _rows = ([9, 7] select _edit) + count _effects;
// lower rows on a small screen, so all of them fit
private _rowH = 0.045 min ((safeZoneH - 0.12) / _rows - GAP);
private _w = safeZoneW * 0.7;
private _h = 0.06 + _rows * (_rowH + GAP) + 0.02;
private _x0 = safeZoneX + (safeZoneW - _w) / 2 + (GVAR(feedback_dialogOffset) select 0);
// at the bottom of the screen, so the storm stays visible above it
private _top = safeZoneY + safeZoneH - _h - 0.02;
private _y0 = _top + (GVAR(feedback_dialogOffset) select 1);

private _fnc_ctrl = {
    params ["_class", "_cx", "_cy", "_cw", ["_text", ""], ["_ch", _rowH]];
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

// a row of buttons to choose from, the first one is "no answer" and also knows the choice
private _fnc_choice = {
    params ["_cx", "_cy", "_cw", "_texts", ["_firstSize", 1]];
    private _size = _cw / (count _texts - 1 + _firstSize);
    private _buttons = [];
    {
        private _width = [_size, _size * _firstSize] select (_forEachIndex isEqualTo 0);
        private _button = ["RscButton", _cx, _cy, _width - 0.003] call _fnc_ctrl;
        _cx = _cx + _width;
        _button ctrlSetFontHeight 0.032;
        _buttons pushBack _button;
        _button setVariable [QGVAR(feedback_text), _x];
        _button setVariable [QGVAR(feedback_index), _forEachIndex];
        _button ctrlAddEventHandler ["ButtonClick", {
            params ["_button"];
            [_button getVariable QGVAR(feedback_buttons), _button getVariable QGVAR(feedback_index)] call FUNC(feedback_setChoice);
        }];
    } forEach _texts;
    { _x setVariable [QGVAR(feedback_buttons), _buttons] } forEach _buttons;
    [_buttons, 0] call FUNC(feedback_setChoice);
    _buttons
};
private _ratings = ["-", "1", "2", "3", "4", "5"];
private _impressions = ["-", LLSTRING(feedback_weak), LLSTRING(feedback_fits), LLSTRING(feedback_strong)];

private _background = ["RscText", 0, _y0, 1, "", _h] call _fnc_ctrl;
_background ctrlSetBackgroundColor [0.08, 0.08, 0.08, 0.92];

private _y = _y0 + 0.01;
private _title = ["RscStructuredText", 0.02, _y, 0.96, "", 0.05] call _fnc_ctrl;
_title ctrlSetStructuredText parseText format [LLSTRING(feedback_dialog_title),
    _displayName, _name, round ((GVAR(feedback_dialogInfo) select 3) * 100), GVAR(feedback_status) get "index", GVAR(feedback_status) get "total"];
_display setVariable [QGVAR(feedback_handle), _title];
_display setVariable [QGVAR(feedback_top), _top];
_display displayAddEventHandler ["MouseButtonDown", { if ( (_this select 1) isEqualTo 0 ) then { [_this select 0, "start"] call FUNC(feedback_moveDialog) } }];
_display displayAddEventHandler ["MouseButtonUp", { [_this select 0, "stop"] call FUNC(feedback_moveDialog) }];
_display displayAddEventHandler ["MouseMoving", { [_this select 0, "move"] call FUNC(feedback_moveDialog) }];
_y = _y + 0.05 + GAP;

if !( _edit ) then {
    private _levels = [0, 0.2, 0.4, 0.6, 0.8, 1];
    ["RscText", 0.02, _y, 0.23, LLSTRING(feedback_dialog_level)] call _fnc_ctrl;
    private _buttons = [0.25, _y, 0.41, _levels apply { format ["%1 %2", round (_x * 100), "%"] }] call _fnc_choice;
    {
        _x setVariable [QGVAR(feedback_level), _levels select _forEachIndex];
        _x ctrlAddEventHandler ["ButtonClick", { [(_this select 0) getVariable QGVAR(feedback_level)] call FUNC(feedback_setLevel) }];
    } forEach _buttons;
    private _now = _levels findIf { abs (_x - _level) < 0.01 };
    [_buttons, _now] call FUNC(feedback_setChoice);

    // the intensity right now, while it moves to the chosen one
    private _back = ["RscText", 0.68, _y, 0.3] call _fnc_ctrl;
    _back ctrlSetBackgroundColor [0.2, 0.2, 0.2, 1];
    private _bar = ["RscProgress", 0.68, _y, 0.3] call _fnc_ctrl;
    _bar ctrlSetTextColor [0.75, 0.5, 0, 1];
    private _value = ["RscText", 0.68, _y, 0.3] call _fnc_ctrl;
    [_bar, _value] spawn {
        params ["_bar", "_value"];
        while { !isNull _bar } do {
            private _current = call FUNC(feedback_getLevel);
            _bar progressSetPosition _current;
            _value ctrlSetText format [LLSTRING(feedback_dialog_now), round (_current * 100), "%"];
            uiSleep 0.05;
        };
    };
    _y = _y + _rowH + GAP;

    ["RscText", 0.02, _y, 0.23, LLSTRING(feedback_dialog_place)] call _fnc_ctrl;
    private _places = [0.25, _y, 0.73, GVAR(feedback_spots) apply { _x select 3 }] call _fnc_choice;
    { _x ctrlAddEventHandler ["ButtonClick", { [(_this select 0) getVariable QGVAR(feedback_index)] spawn FUNC(feedback_setView) }] } forEach _places;
    [_places, GVAR(feedback_viewIndex)] call FUNC(feedback_setChoice);
    _y = _y + _rowH + GAP * 2;
};

["RscText", 0.02, _y, 0.23, LLSTRING(feedback_dialog_overall)] call _fnc_ctrl;
private _overall = [0.25, _y, 0.21, _ratings] call _fnc_choice;
["RscText", 0.5, _y, 0.3, LLSTRING(feedback_dialog_tooMuch)] call _fnc_ctrl;
private _tooMuch = [0.8, _y, 0.18, ["-", LLSTRING(feedback_never), "20 %", "40 %", "60 %", "80 %", "100 %"]] call _fnc_combo;
_y = _y + _rowH + GAP * 2;

{
    _x params ["_column", "_cw", "_text"];
    private _ctrl = ["RscText", _column, _y, _cw, _text] call _fnc_ctrl;
    _ctrl ctrlSetTextColor [1, 0.7, 0, 1];
} forEach [
    [0.02, 0.23, LLSTRING(feedback_dialog_effect)],
    [0.25, 0.21, LLSTRING(feedback_dialog_rating)],
    [0.47, 0.31, LLSTRING(feedback_dialog_impression)],
    [0.79, 0.19, LLSTRING(feedback_dialog_note)]
];
_y = _y + _rowH + GAP;

private _effectCtrls = _effects apply {
    _x params ["_effect", "_text"];
    ["RscText", 0.02, _y, 0.23, _text] call _fnc_ctrl;
    private _row = [
        _effect,
        [0.25, _y, 0.21, _ratings] call _fnc_choice,
        [0.47, _y, 0.31, _impressions, 0.35] call _fnc_choice,
        ["RscEdit", 0.79, _y, 0.19] call _fnc_ctrl
    ];
    _y = _y + _rowH + GAP;
    _row
};

_y = _y + GAP;
["RscText", 0.02, _y, 0.23, LLSTRING(feedback_dialog_start)] call _fnc_ctrl;
private _start = ["RscEdit", 0.25, _y, 0.73] call _fnc_ctrl;
_y = _y + _rowH + GAP;
["RscText", 0.02, _y, 0.23, LLSTRING(feedback_dialog_notes)] call _fnc_ctrl;
private _notes = ["RscEdit", 0.25, _y, 0.73] call _fnc_ctrl;
_y = _y + _rowH + GAP * 3;

{
    _x params ["_action", "_column", "_cw", "_text"];
    private _button = ["RscButton", _column, _y, _cw, _text] call _fnc_ctrl;
    _button setVariable [QGVAR(feedback_action), _action];
    _button ctrlAddEventHandler ["ButtonClick", { [(_this select 0) getVariable QGVAR(feedback_action)] call FUNC(feedback_dialogResult) }];
} forEach ([
    [
        ["save", 0.02, 0.2, LLSTRING(feedback_button_save)],
        ["look", 0.24, 0.16, LLSTRING(feedback_button_look)],
        ["repeat", 0.42, 0.18, LLSTRING(feedback_button_repeat)],
        ["skip", 0.62, 0.16, LLSTRING(feedback_button_skip)],
        ["quit", 0.8, 0.18, LLSTRING(feedback_button_quit)]
    ],
    [ ["save", 0.02, 0.3, LLSTRING(feedback_button_save)], ["quit", 0.78, 0.2, LLSTRING(feedback_button_quit)] ]
] select _edit);

GVAR(feedback_dialogCtrls) = createHashMapFromArray [
    ["overall", _overall], ["tooMuch", _tooMuch], ["effects", _effectCtrls], ["start", _start], ["notes", _notes]
];

// the answers of the last time
private _lastEffects = [_last, "effects", createHashMap] call FUNC(feedback_getValue);
[_overall, [_last, "overall", -1] call FUNC(feedback_getValue)] call FUNC(feedback_setChoice);
_tooMuch lbSetCurSel (([0, 20, 40, 60, 80, 100] find ([_last, "tooMuchFrom", -1] call FUNC(feedback_getValue))) + 1);
_start ctrlSetText ([_last, "start", ""] call FUNC(feedback_getValue));
_notes ctrlSetText ([_last, "notes", ""] call FUNC(feedback_getValue));
{
    _x params ["_effect", "_rating", "_impression", "_note"];
    private _values = [_lastEffects, _effect, createHashMap] call FUNC(feedback_getValue);
    [_rating, [_values, "rating", -1] call FUNC(feedback_getValue)] call FUNC(feedback_setChoice);
    [_impression, (["weak", "fits", "strong"] find ([_values, "impression", ""] call FUNC(feedback_getValue))) + 1] call FUNC(feedback_setChoice);
    _note ctrlSetText ([_values, "note", ""] call FUNC(feedback_getValue));
} forEach _effectCtrls;

// self test, second time: the answers of the first time must be back
if ( GVAR(feedback_selftest) && _edit ) then {
    uiSleep 1;
    private _same = ((_overall select 0) getVariable QGVAR(feedback_choice)) isEqualTo 4 && { lbCurSel _tooMuch isEqualTo 5 } && { ctrlText _start isEqualTo "self test: start" } && { (ctrlText _notes) select [0, 10] isEqualTo "self test:" };
    { _same = _same && { (((_x select 1) select 0) getVariable QGVAR(feedback_choice)) isEqualTo 5 } && { (((_x select 2) select 0) getVariable QGVAR(feedback_choice)) isEqualTo 2 } && { ctrlText (_x select 3) isEqualTo "self test, ""quoted"" | piped" } } forEach _effectCtrls;
    [_same, "the last rating is back in the dialog"] call FUNC(feedback_selftestCheck);
    ["save"] call FUNC(feedback_dialogResult);
};

// self test, first time: fill in every field and press save
if ( GVAR(feedback_selftest) && !_edit ) then {
    uiSleep 1;
    if ( missionNamespace getVariable [QGVAR(feedback_selftestLook), false] ) then {
        GVAR(feedback_selftestLook) = false;
        [((_overall select 0) getVariable QGVAR(feedback_choice)) isEqualTo 4 && { lbCurSel _tooMuch isEqualTo 5 }, "the answers are still there after looking around"] call FUNC(feedback_selftestCheck);
    };
    [_overall, 4] call FUNC(feedback_setChoice);
    _tooMuch lbSetCurSel 5;
    {
        _x params ["", "_rating", "_impression", "_note"];
        [_rating, 5] call FUNC(feedback_setChoice);
        [_impression, 2] call FUNC(feedback_setChoice);
        _note ctrlSetText "self test, ""quoted"" | piped";
    } forEach _effectCtrls;
    if ( isNil QGVAR(feedback_selftestLook) ) then {
        GVAR(feedback_selftestLook) = true;
        [] spawn { waitUntil { GVAR(feedback_looking) }; uiSleep 1; GVAR(feedback_command) = "open" };
        ["look"] call FUNC(feedback_dialogResult);
    };
    if ( GVAR(feedback_dialogResult) isEqualTo "" ) then {
        [0.4] call FUNC(feedback_setLevel);
        uiSleep 3;
        // the strongest effect: a coef can make the others weaker
        private _slots = (missionNamespace getVariable [QEGVAR(core,state), createHashMap]) getOrDefault ["slots", createHashMap];
        private _intensity = selectMax (values _slots apply { _x select 3 });
        [abs (_intensity - 0.4) < 0.01, format ["the storm follows the buttons for the intensity: %1", _intensity]] call FUNC(feedback_selftestCheck);

        // long enough to see whether the RPT cuts long lines
        private _long = "self test: ä ö ü ß.";
        for "_i" from 1 to 80 do { _long = _long + " 0123456789" };
        _start ctrlSetText "self test: start";
        _notes ctrlSetText _long;
        ["save"] call FUNC(feedback_dialogResult);
    };
};

waitUntil { GVAR(feedback_dialogResult) isNotEqualTo "" };
if ( GVAR(feedback_dialogResult) isEqualTo "look" ) exitWith {
    GVAR(feedback_draft) = GVAR(feedback_dialogData);
    GVAR(feedback_draft) set ["reached", GVAR(feedback_dialogInfo) select 3];
    GVAR(feedback_command) = "";
    GVAR(feedback_looking) = true;
    waitUntil { uiSleep 0.1; GVAR(feedback_command) isEqualTo "open" };
    GVAR(feedback_command) = "";
    GVAR(feedback_looking) = false;
    waitUntil { isNull findDisplay 77100 };
    [_name, _displayName] call FUNC(feedback_dialog)
};
if ( GVAR(feedback_dialogResult) isEqualTo "save" ) then { [_name, _edit] call FUNC(feedback_save) };
GVAR(feedback_dialogResult)
