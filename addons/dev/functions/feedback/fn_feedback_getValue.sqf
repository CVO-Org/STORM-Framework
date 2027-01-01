#include "..\..\script_component.hpp"

/*
* Author: Zorn
* A value of a rating that came back from JSON. "No answer" is null there, which is nil in the game.
*
* Arguments:
* 0: Rating, or the part of an effect <HASHMAP>
* 1: Key <STRING>
* 2: Value without an answer. An answer of another type doesn't count <ANY>
*
* Return Value:
* The value <ANY>
*
* Example:
* [_rating, "overall", -1] call storm_dev_fnc_feedback_getValue;
*
* Public: No
*/

params ["_map", "_key", "_default"];

private _value = _map get _key;
if ( isNil "_value" || { !(_value isEqualType _default) } ) exitWith { _default };
_value
