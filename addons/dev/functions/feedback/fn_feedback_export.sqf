#include "..\..\script_component.hpp"

/*
* Author: Zorn
* All saved ratings as text for a GitHub issue: a table, the notes, and folded in the ratings as JSON.
* tools\feedback-report.ps1 reads the JSON from a file with this text. The text is always English, except for names and notes.
*
* Arguments:
* 0: Copy it to the clipboard <BOOL> (default: true)
*
* Return Value:
* The text, "" without ratings <STRING>
*
* Example:
* [false] call storm_dev_fnc_feedback_export;
*
* Public: No
*/

// GitHub allows 65536 characters
#define MAX_LENGTH 65000

params [["_copy", true, [true]]];

if ( count GVAR(feedback_ratings) isEqualTo 0 ) exitWith { "" };

// a note can have any character, some of them would break the table or be read as HTML
private _fnc_clean = {
    private _text = _this;
    {
        _x params ["_character", "_replacement"];
        _text = (_text splitString _character) joinString _replacement;
    } forEach [["&", "&amp;"], ["<", "&lt;"], ["|", "&#124;"], [endl, " "]];
    _text
};
private _fnc_score = {
    params ["_map", "_key"];
    private _score = [_map, _key, -1] call FUNC(feedback_getValue);
    [str _score, "-"] select (_score < 0)
};

private _names = createHashMapFromArray ((["CfgStorm_Presets"] call EFUNC(core,listPresets)) apply { [toLowerANSI (_x select 0), _x select 1] });
private _presets = keys GVAR(feedback_ratings);
_presets sort true;

private _table = ["| Storm | Overall (1-5) | Too much from | Effects | Rated with |", "|---|---|---|---|---|"];
private _notes = [];
private _raw = [];
{
    private _rating = [_x] call FUNC(feedback_getRating);
    if ( count _rating isEqualTo 0 ) then { continue };

    private _preset = [_rating, "preset", _x] call FUNC(feedback_getValue);
    private _name = (_names getOrDefault [_x, [_rating, "displayName", _preset] call FUNC(feedback_getValue)]) call _fnc_clean;
    private _tooMuch = [_rating, "tooMuchFrom", -1] call FUNC(feedback_getValue);
    private _effects = [_rating, "effects", createHashMap] call FUNC(feedback_getValue);

    private _scores = [];
    private _lines = [];
    {
        private _text = [_rating, _x, ""] call FUNC(feedback_getValue);
        if ( _text isNotEqualTo "" ) then { _lines pushBack format ["- %1: %2", ["General", "Start of the storm"] select _forEachIndex, _text call _fnc_clean] };
    } forEach ["notes", "start"];

    private _effectNames = keys _effects;
    _effectNames sort true;
    {
        private _values = [_effects, _x, createHashMap] call FUNC(feedback_getValue);
        private _score = [_values, "rating"] call _fnc_score;
        private _impression = [_values, "impression", ""] call FUNC(feedback_getValue);
        if ( _score isNotEqualTo "-" || { _impression isNotEqualTo "" } ) then {
            // "fits", or "too weak" and "too strong"
            if ( _impression in ["weak", "strong"] ) then { _impression = "too " + _impression };
            _scores pushBack (([_x, _score, _impression] select { !(_x in ["", "-"]) }) joinString " ");
        };
        private _note = [_values, "note", ""] call FUNC(feedback_getValue);
        if ( _note isNotEqualTo "" ) then { _lines pushBack format ["- %1: %2", _x, _note call _fnc_clean] };
    } forEach _effectNames;

    _table pushBack format ["| %1 | %2 | %3 | %4 | %5 |",
        _name,
        [_rating, "overall"] call _fnc_score,
        switch ( true ) do {
            case ( _tooMuch < 0 ): { "-" };
            case ( _tooMuch isEqualTo 0 ): { "never" };
            default { str _tooMuch + " %" };
        },
        _scores joinString ", ",
        format ["%1, %2, %3:00", [_rating, "version", "?"] call FUNC(feedback_getValue), [_rating, "world", "?"] call FUNC(feedback_getValue), [_rating, "hour", -1] call FUNC(feedback_getValue)]
    ];
    if ( _lines isNotEqualTo [] ) then { _notes append (["", format ["### %1 (`%2`)", _name, _preset]] + _lines) };
    _raw pushBack ("[storm][feedback] rating|" + (GVAR(feedback_ratings) get _x select 1));
} forEach _presets;

private _text = ([format ["Ratings of %1 of %2 storms, from the scenario STORM Feedback.", count _raw, count _names], ""] + _table) joinString endl;
if ( _notes isNotEqualTo [] ) then { _text = _text + endl + endl + "## Notes" + endl + (_notes joinString endl) };

private _data = (["", "", "<details><summary>Data for tools/feedback-report.ps1</summary>", "", "~~~~~text"] + _raw + ["~~~~~", "", "</details>", ""]) joinString endl;
if ( count _text + count _data < MAX_LENGTH ) then { _text = _text + _data };

if ( _copy ) then {
    // umlauts
    forceUnicode 1;
    copyToClipboard _text;
};
_text
