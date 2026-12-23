/*
* Author: Zorn
* Writes the rating of the dialog to the RPT as one JSON line, and keeps it in the profile in case the game crashes:
*   profileNamespace "storm_feedback_ratings": preset in lower case -> [round, JSON] of the last rating
*
* JSON: round, preset, displayName, time (UTC), level (intensity reached, 0..1), view, hour, clouds, world, version,
*       overall (0..5), tooMuchFrom (0 never, else %), notes, effects: {effect: {rating, impression, note}}.
*       No answer is null.
*
* Arguments:
* 0: Storm preset <STRING>
*
* Return Value:
* None
*
* Example:
* ["storm_presets_Sandstorm"] call feedback_fnc_save;
*
* Public: No
*/

params ["_name"];

private _utc = systemTimeUTC apply { [str _x, "0" + str _x] select (_x < 10) };
private _data = +feedback_dialogData;
{ _data set _x } forEach [
    ["round", feedback_round],
    ["preset", _name],
    ["displayName", feedback_dialogInfo select 1],
    ["time", format ["%1-%2-%3T%4:%5:%6Z", _utc select 0, _utc select 1, _utc select 2, _utc select 3, _utc select 4, _utc select 5]],
    ["level", feedback_dialogInfo select 3],
    ["view", (feedback_spots select feedback_viewIndex) select 0],
    ["hour", date select 3],
    ["clouds", ["feedback_clouds", 1] call BIS_fnc_getParamValue],
    ["world", worldName],
    ["version", getText (configFile >> "CfgPatches" >> "storm_main" >> "versionStr")]
];

private _json = toJSON _data;
["rating", _json] call feedback_fnc_log;

// a self test must not hide storms from "leave out rated storms"
if ( feedback_selftest ) exitWith {
    // the JSON must come back as it went in
    private _back = fromJSON _json;
    private _same = (_back get "notes") isEqualTo (_data get "notes") && { (_back get "overall") isEqualTo (_data get "overall") };
    if !( _same ) then { feedback_selftestFails = feedback_selftestFails + 1 };
    diag_log text format ["[ AUTOTEST ] [ %1 ] JSON round trip of %2, %3 characters", ["FAIL    ", "PASS    "] select _same, _name, count _json];
};

private _ratings = profileNamespace getVariable ["storm_feedback_ratings", createHashMap];
_ratings set [toLowerANSI _name, [feedback_round, _json]];
profileNamespace setVariable ["storm_feedback_ratings", _ratings];
saveProfileNamespace;
