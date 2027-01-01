#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The last rating of a storm as text for the list.
*
* Arguments:
* 0: Storm preset <STRING>
*
* Return Value:
* Structured text <STRUCTURED TEXT>
*
* Example:
* ["storm_presets_Sandstorm"] call storm_dev_fnc_feedback_describe;
*
* Public: No
*/

params ["_name"];

private _rating = [_name] call FUNC(feedback_getRating);
if ( count _rating isEqualTo 0 ) exitWith { composeText [text LLSTRING(feedback_list_noRating)] };

private _fnc_score = {
    params ["_map", "_key"];
    private _score = [_map, _key, -1] call FUNC(feedback_getValue);
    [str _score + " / 5", "-"] select (_score < 0)
};

// text and not parseText: a note can have any character
private _lines = [
    text format [LLSTRING(feedback_list_rated), ([_rating, "time", ""] call FUNC(feedback_getValue)) select [0, 10], [_rating, "version", ""] call FUNC(feedback_getValue)],
    lineBreak,
    text format ["%1: %2", LLSTRING(feedback_dialog_overall), [_rating, "overall"] call _fnc_score],
    lineBreak
];
private _tooMuch = [_rating, "tooMuchFrom", -1] call FUNC(feedback_getValue);
if ( _tooMuch >= 0 ) then {
    private _step = [str _tooMuch + " %", LLSTRING(feedback_never)] select (_tooMuch isEqualTo 0);
    _lines append [text format ["%1: %2", LLSTRING(feedback_dialog_tooMuch), _step], lineBreak];
};
_lines pushBack lineBreak;

private _effects = [_rating, "effects", createHashMap] call FUNC(feedback_getValue);
{
    _x params ["_effect", "_text"];
    private _values = [_effects, _effect, createHashMap] call FUNC(feedback_getValue);
    private _line = format ["%1: %2", _text, [_values, "rating"] call _fnc_score];
    private _impression = [_values, "impression", ""] call FUNC(feedback_getValue);
    if ( _impression isNotEqualTo "" ) then { _line = _line + ", " + (switch ( _impression ) do { case "weak": { LLSTRING(feedback_weak) }; case "fits": { LLSTRING(feedback_fits) }; default { LLSTRING(feedback_strong) } }) };
    _lines append [text _line, lineBreak];

    private _note = [_values, "note", ""] call FUNC(feedback_getValue);
    if ( _note isNotEqualTo "" ) then { _lines append [text ("    " + _note), lineBreak] };
} forEach ([_name] call FUNC(feedback_effects));

private _start = [_rating, "start", ""] call FUNC(feedback_getValue);
if ( _start isNotEqualTo "" ) then { _lines append [lineBreak, text format ["%1: %2", LLSTRING(feedback_dialog_start), _start], lineBreak] };

private _notes = [_rating, "notes", ""] call FUNC(feedback_getValue);
if ( _notes isNotEqualTo "" ) then { _lines append [lineBreak, text _notes] };

composeText _lines
