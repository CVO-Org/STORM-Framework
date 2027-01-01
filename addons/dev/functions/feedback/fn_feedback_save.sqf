#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Writes the rating of the dialog to the RPT as JSON (fn_logRating.sqf), and keeps it in the profile, so the list shows it the next time:
*   profileNamespace "storm_dev_feedback_ratings": preset in lower case -> [round, JSON] of the last rating
*
* JSON: round, preset, displayName, time (UTC), level (intensity reached, 0..1), view, hour, clouds, world, version,
*       overall (1..5), tooMuchFrom (0 never, else %), start (note on how the storm begins), notes, effects: {effect: {rating, impression, note}}.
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
* ["storm_presets_Sandstorm"] call storm_dev_fnc_feedback_save;
*
* Public: No
*/

params ["_name", ["_edit", false]];

private _utc = systemTimeUTC apply { [str _x, "0" + str _x] select (_x < 10) };
private _data = +GVAR(feedback_dialogData);
{ _data set _x } forEach [
    ["round", GVAR(feedback_round)],
    ["preset", _name],
    ["displayName", GVAR(feedback_dialogInfo) select 1],
    ["time", format ["%1-%2-%3T%4:%5:%6Z", _utc select 0, _utc select 1, _utc select 2, _utc select 3, _utc select 4, _utc select 5]],
    ["level", GVAR(feedback_dialogInfo) select 3],
    ["view", (GVAR(feedback_spots) select GVAR(feedback_viewIndex)) select 0],
    ["hour", date select 3],
    ["clouds", GET_CLOUDS],
    ["world", worldName],
    ["version", getText (configFile >> "CfgPatches" >> "storm_main" >> "versionStr")]
];

if ( _edit ) then {
    private _last = [_name] call FUNC(feedback_getRating);
    { if ( _x in _last ) then { _data set [_x, _last get _x] } } forEach ["level", "view", "hour", "clouds", "world", "version"];
};

private _json = toJSON _data;

[GVAR(feedback_round), _json] call FUNC(feedback_logRating);

GVAR(feedback_ratings) set [toLowerANSI _name, [GVAR(feedback_round), _json]];

// a self test must not change the ratings of the profile
if ( GVAR(feedback_selftest) ) exitWith {
    // the JSON must come back as it went in
    private _back = fromJSON _json;
    private _same = (_back get "notes") isEqualTo (_data get "notes") && { (_back get "overall") isEqualTo (_data get "overall") };
    [_same, format ["JSON round trip of %1, %2 characters", _name, count _json]] call FUNC(feedback_selftestCheck);
};

profileNamespace setVariable ["storm_dev_feedback_ratings", GVAR(feedback_ratings)];
saveProfileNamespace;
