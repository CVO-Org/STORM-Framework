#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Writes a rating to the RPT, for tools\feedback-report.ps1: a new one right away, and all saved ones when the mission starts.
* The game keeps only its 10 newest RPT files, so the ratings of an old round would be lost for the report otherwise.
*
* The game also cuts a line after about 1000 bytes, so the JSON goes into several short ones:
*   part|<round>|<preset> <time>|<number of this part>|<number of parts>|<text>|
*
* Arguments:
* 0: Round of the rating <STRING>
* 1: The rating as JSON, see fn_save.sqf <STRING>
*
* Return Value:
* The rating could be read <BOOL>
*
* Example:
* ["R20261225T030813", _json] call storm_dev_fnc_feedback_logRating;
*
* Public: No
*/

#define PART_LENGTH 300

params [["_round", "", [""]], ["_json", "", [""]]];

private _rating = fromJSON _json;
if ( isNil "_rating" || { !(_rating isEqualType createHashMap) } ) exitWith { false };

private _key = format ["%1 %2", _rating getOrDefault ["preset", ""], _rating getOrDefault ["time", ""]];
// split as numbers, so that no umlaut is cut in half
private _characters = toArray _json;
private _parts = ceil (count _characters / PART_LENGTH);
for "_i" from 1 to _parts do {
    ["part", _round, _key, str _i, str _parts, toString (_characters select [(_i - 1) * PART_LENGTH, PART_LENGTH]), ""] call FUNC(feedback_log);
};
true
