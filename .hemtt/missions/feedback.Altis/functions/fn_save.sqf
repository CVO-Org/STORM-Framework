/*
* Author: Zorn
* Writes the rating of the dialog to the RPT as one JSON line, and keeps it in the profile, so the list shows it the next time:
*   profileNamespace "storm_feedback_ratings": preset in lower case -> [round, JSON] of the last rating
*
* JSON: round, preset, displayName, time (UTC), level (intensity reached, 0..1), view, hour, clouds, world, version,
*       overall (1..5), tooMuchFrom (0 never, else %), notes, effects: {effect: {rating, impression, note}}.
*       No answer is null.
*
* Arguments:
* 0: Storm preset <STRING>
* 1: Only the answers are new: level, place, time of day, clouds, terrain and version stay those of the last rating <BOOL> (default: false)
*
* Return Value:
* None
*
* Example:
* ["storm_presets_Sandstorm"] call feedback_fnc_save;
*
* Public: No
*/

params ["_name", ["_edit", false]];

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

if ( _edit ) then {
    private _last = [_name] call feedback_fnc_getRating;
    { if ( _x in _last ) then { _data set [_x, _last get _x] } } forEach ["level", "view", "hour", "clouds", "world", "version"];
};

private _json = toJSON _data;

// the game cuts a line of the RPT after about 1000 bytes. Split as numbers, so that no umlaut is cut in half
private _characters = toArray _json;
private _parts = ceil (count _characters / 300);
for "_i" from 1 to _parts do {
    ["part", feedback_round, _name + " " + (_data get "time"), str _i, str _parts, toString (_characters select [(_i - 1) * 300, 300]), ""] call feedback_fnc_log;
};

feedback_ratings set [toLowerANSI _name, [feedback_round, _json]];

// a self test must not change the ratings of the profile
if ( feedback_selftest ) exitWith {
    // the JSON must come back as it went in
    private _back = fromJSON _json;
    private _same = (_back get "notes") isEqualTo (_data get "notes") && { (_back get "overall") isEqualTo (_data get "overall") };
    [_same, format ["JSON round trip of %1, %2 characters", _name, count _json]] call feedback_fnc_selftestCheck;
};

profileNamespace setVariable ["storm_feedback_ratings", feedback_ratings];
saveProfileNamespace;
