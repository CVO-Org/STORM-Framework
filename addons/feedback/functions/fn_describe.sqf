#include "..\script_component.hpp"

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
* ["storm_presets_Sandstorm"] call storm_feedback_fnc_describe;
*
* Public: No
*/

params ["_name"];

private _rating = [_name] call FUNC(getRating);
if ( count _rating isEqualTo 0 ) exitWith { composeText [text LLSTRING(list_noRating)] };

private _fnc_score = {
    params ["_map", "_key"];
    private _score = [_map, _key, -1] call FUNC(getValue);
    [str _score + " / 5", "-"] select (_score < 0)
};

// text and not parseText: a note can have any character
private _lines = [
    text format [LLSTRING(list_rated), ([_rating, "time", ""] call FUNC(getValue)) select [0, 10], [_rating, "version", ""] call FUNC(getValue)],
    lineBreak,
    text format ["%1: %2", LLSTRING(dialog_overall), [_rating, "overall"] call _fnc_score],
    lineBreak
];
private _tooMuch = [_rating, "tooMuchFrom", -1] call FUNC(getValue);
if ( _tooMuch >= 0 ) then {
    private _step = [str _tooMuch + " %", LLSTRING(never)] select (_tooMuch isEqualTo 0);
    _lines append [text format ["%1: %2", LLSTRING(dialog_tooMuch), _step], lineBreak];
};
_lines pushBack lineBreak;

private _effects = [_rating, "effects", createHashMap] call FUNC(getValue);
{
    _x params ["_effect", "_text"];
    private _values = [_effects, _effect, createHashMap] call FUNC(getValue);
    private _line = format ["%1: %2", _text, [_values, "rating"] call _fnc_score];
    private _impression = [_values, "impression", ""] call FUNC(getValue);
    if ( _impression isNotEqualTo "" ) then { _line = _line + ", " + (switch ( _impression ) do { case "weak": { LLSTRING(weak) }; case "fits": { LLSTRING(fits) }; default { LLSTRING(strong) } }) };
    _lines append [text _line, lineBreak];

    private _note = [_values, "note", ""] call FUNC(getValue);
    if ( _note isNotEqualTo "" ) then { _lines append [text ("    " + _note), lineBreak] };
} forEach ([_name] call FUNC(effects));

private _start = [_rating, "start", ""] call FUNC(getValue);
if ( _start isNotEqualTo "" ) then { _lines append [lineBreak, text format ["%1: %2", LLSTRING(dialog_start), _start], lineBreak] };

private _notes = [_rating, "notes", ""] call FUNC(getValue);
if ( _notes isNotEqualTo "" ) then { _lines append [lineBreak, text _notes] };

composeText _lines
