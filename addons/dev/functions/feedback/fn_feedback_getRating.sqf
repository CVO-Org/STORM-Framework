#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The last rating of a storm, from the profile or this session. For the fields see fn_save.sqf.
*
* Arguments:
* 0: Storm preset <STRING>
*
* Return Value:
* The rating, empty without one <HASHMAP>
*
* Example:
* ["storm_presets_Sandstorm"] call storm_dev_fnc_feedback_getRating;
*
* Public: No
*/

params ["_name"];

(GVAR(feedback_ratings) getOrDefault [toLowerANSI _name, []]) params ["", ["_json", "{}", [""]]];
private _rating = fromJSON _json;
if ( isNil "_rating" || { !(_rating isEqualType createHashMap) } ) exitWith { createHashMap };
_rating
