#include "..\script_component.hpp"

/*
* Author: Zorn
* Lists the modifiers of a storm in the order of the config: those of the mod first, then those that the mission adds.
*
* Arguments:
* 0: Storm, not case-sensitive <STRING>
*
* Return Value:
* [class name, display name, description] per modifier. Without a display name it is the class name <ARRAY>
*
* Example:
* ["Sandstorm"] call storm_core_fnc_listModifiers
*
* Public: Yes
*/

params [ ["_storm", "", [""]] ];

private _modifiers = values ((["CfgStorms", _storm] call FUNC(loadClass)) getOrDefault ["modifiers", createHashMap]);
_modifiers = _modifiers select { _x isEqualType createHashMap } apply { [_x get "index", _x] };
// every index is different, so the HashMaps are never compared
_modifiers = [_modifiers, [], { _x select 0 }] call BIS_fnc_sortBy;

_modifiers apply {
    private _modifier = _x select 1;
    private _name = _modifier get "classname";
    private _displayName = _modifier getOrDefault ["displayname", ""];
    [_name, [_displayName, _name] select (_displayName isEqualTo ""), _modifier getOrDefault ["description", ""]]
}
