/*
* Author: Zorn
* Ends a battle and writes its result to the RPT as one JSON line. The soldiers who are left are deleted, the others have the frame
* rate for themselves.
*
* JSON: run, pass, condition, intensity, battle, swapped, outcome (west, east, both out, undecided), reason (eliminated, time limit,
*       no shots), duration, men (per side), noticed ([seconds, metres] per side, -1 never), firstShot (per side), shots, hits, out
*       (per side), friendlyHits, distances ([shots, hits] per class of DISTANCE_CLASSES, both sides).
* All values per side: west first.
*
* Arguments:
* 0: Battle <HASHMAP>
* 1: Outcome <STRING>
* 2: Reason <STRING>
* 3: Duration in seconds <NUMBER>
*
* Return Value:
* None
*
* Example:
* [_battle, "west", "eliminated", 93] call aibattle_fnc_battleOver;
*
* Public: No
*/

params ["_battle", "_outcome", "_reason", "_duration"];

_battle set ["over", true];
private _fnc_round = { round (_this * 10) / 10 };

private _data = createHashMapFromArray [
    ["run", aibattle_run],
    ["pass", aibattle_pass],
    ["condition", aibattle_condition],
    ["intensity", aibattle_intensity],
    ["battle", _battle get "index"],
    ["swapped", _battle get "swapped"],
    ["outcome", _outcome],
    ["reason", _reason],
    ["duration", _duration call _fnc_round],
    ["men", (_battle get "units") apply { count _x }],
    ["noticed", (_battle get "noticed") apply { _x apply { _x call _fnc_round } }],
    ["firstShot", (_battle get "firstShot") apply { _x call _fnc_round }],
    ["shots", _battle get "shots"],
    ["hits", _battle get "hits"],
    ["out", _battle get "out"],
    ["friendlyHits", _battle get "friendlyHits"],
    ["distances", _battle get "distances"]
];
["battle", toJSON _data] call aibattle_fnc_log;
aibattle_count = aibattle_count + 1;

// the groups go with their last soldier
{ { deleteVehicle _x } forEach _x } forEach (_battle get "units");
