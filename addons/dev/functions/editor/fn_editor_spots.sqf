#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The spots of a terrain from CfgStorm_Editor, also those of other mods.
*
* Arguments:
* 0: worldName <STRING> (default: worldName)
*
* Return Value:
* Spots, sorted by name: [[displayName, position, direction], ...] <ARRAY>
*
* Example:
* [] call storm_dev_fnc_editor_spots
*
* Public: No
*/

params [ ["_world", worldName, [""]] ];

private _spots = ("true" configClasses (configFile >> "CfgStorm_Editor" >> "Spots" >> _world)) apply {
    private _name = getText (_x >> "displayName");
    [[configName _x, _name] select (_name isNotEqualTo ""), getArray (_x >> "position"), getNumber (_x >> "direction")]
};
_spots = _spots select { count (_x select 1) isEqualTo 3 };
_spots sort true;
_spots
