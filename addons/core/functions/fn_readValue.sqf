#include "..\script_component.hpp"

/*
* Author: Zorn
* Reads a single config value.
*
* Arguments:
* 0: Config entry, not a class <CONFIG>
*
* Return Value:
* Value <NUMBER, STRING, ARRAY>
*
* Example:
* [configFile >> "CfgStorm_Presets" >> "storm_presets_SnowStorm" >> "scope"] call storm_core_fnc_readValue
*
* Public: No
*/

params [ ["_entry", configNull, [configNull]] ];

if ( isNumber _entry ) exitWith { getNumber _entry };
if ( isArray _entry )  exitWith { getArray _entry };

getText _entry
