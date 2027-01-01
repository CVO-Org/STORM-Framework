#include "..\..\script_component.hpp"

/*
* Author: Zorn
* A button of the rating dialog: reads the answers (only for "save") and closes the dialog.
* No answer is objNull, which toJSON writes as null.
*
* Arguments:
* 0: "save", "repeat", "skip" or "quit" <STRING>
*
* Return Value:
* None
*
* Example:
* ["save"] call storm_dev_fnc_feedback_dialogResult;
*
* Public: No
*/

params ["_action"];

// "look" keeps the answers until the dialog opens again
if ( _action in ["save", "look"] ) then {
    private _fnc_rating = { private _rating = (_this select 0) getVariable QGVAR(feedback_choice); [objNull, _rating] select (_rating > 0) };
    private _fnc_text = { private _text = ctrlText _this; [objNull, _text] select (_text isNotEqualTo "") };

    private _tooMuch = lbCurSel (GVAR(feedback_dialogCtrls) get "tooMuch");
    private _effects = createHashMap;
    {
        _x params ["_effect", "_rating", "_impression", "_note"];
        private _index = (_impression select 0) getVariable QGVAR(feedback_choice);
        _effects set [_effect, createHashMapFromArray [
            ["rating", _rating call _fnc_rating],
            ["impression", [objNull, "weak", "fits", "strong"] select _index],
            ["note", _note call _fnc_text]
        ]];
    } forEach (GVAR(feedback_dialogCtrls) get "effects");

    GVAR(feedback_dialogData) = createHashMapFromArray [
        ["overall", (GVAR(feedback_dialogCtrls) get "overall") call _fnc_rating],
        // 0: never too much, else the intensity in %
        ["tooMuchFrom", [objNull, 0, 20, 40, 60, 80, 100] select (_tooMuch max 0)],
        ["effects", _effects],
        ["start", (GVAR(feedback_dialogCtrls) get "start") call _fnc_text],
        ["notes", (GVAR(feedback_dialogCtrls) get "notes") call _fnc_text]
    ];
};

GVAR(feedback_dialogResult) = _action;
(findDisplay 77100) closeDisplay 1;
