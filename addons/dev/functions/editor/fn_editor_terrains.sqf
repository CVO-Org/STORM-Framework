#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The terrains that are loaded, for the terrain change. Spots aren't needed: without them the player picks the start on the map.
*
* Arguments:
* None
*
* Return Value:
* Terrains, sorted by name: [[worldName, displayName], ...] <ARRAY>
*
* Example:
* [] call storm_dev_fnc_editor_terrains
*
* Public: No
*/

private _terrains = ("isText (_x >> 'worldName') && { getText (_x >> 'description') isNotEqualTo '' }" configClasses (configFile >> "CfgWorlds"))
    select { !(configName _x in ["DefaultWorld", "CAWorld"]) && { getNumber (_x >> "mapSize") > 0 || { (configName _x) == worldName } } }
    apply { [configName _x, getText (_x >> "description")] };
_terrains = _terrains apply { [_x select 1, _x select 0] };
_terrains sort true;
_terrains apply { [_x select 1, _x select 0] }
