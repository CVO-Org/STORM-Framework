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
* ["save"] call feedback_fnc_dialogResult;
*
* Public: No
*/

params ["_action"];

if ( _action isEqualTo "save" ) then {
    private _fnc_rating = { private _index = lbCurSel _this; [objNull, _index - 1] select (_index > 0) };
    private _fnc_text = { private _text = ctrlText _this; [objNull, _text] select (_text isNotEqualTo "") };

    private _tooMuch = lbCurSel (feedback_dialogCtrls get "tooMuch");
    private _effects = createHashMap;
    {
        _x params ["_effect", "_rating", "_impression", "_note"];
        private _index = lbCurSel _impression;
        _effects set [_effect, createHashMapFromArray [
            ["rating", _rating call _fnc_rating],
            ["impression", [objNull, "weak", "fits", "strong"] select (_index max 0)],
            ["note", _note call _fnc_text]
        ]];
    } forEach (feedback_dialogCtrls get "effects");

    feedback_dialogData = createHashMapFromArray [
        ["overall", (feedback_dialogCtrls get "overall") call _fnc_rating],
        // 0: never too much, else the intensity in %
        ["tooMuchFrom", [objNull, 0, 20, 40, 60, 80, 100] select (_tooMuch max 0)],
        ["effects", _effects],
        ["notes", (feedback_dialogCtrls get "notes") call _fnc_text]
    ];
};

feedback_dialogResult = _action;
closeDialog 1;
