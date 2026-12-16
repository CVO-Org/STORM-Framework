#include "..\script_component.hpp"

/*
* Author: Zorn
* Checks if a unit wears something that protects the eyes in a storm: goggles, a closed helmet or a mask.
*
* Notes:
* - Night vision goggles normally don't protect: they leave gaps at the sides, and otherwise everyone would turn them on in a
*   storm. They only count if their config or the list in the settings says so.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* The eyes are protected <BOOL>
*
* Example:
* [player] call storm_core_fnc_hasEyeProtection
*
* Public: Yes
*/

params [ ["_unit", objNull, [objNull]] ];

([goggles _unit, headgear _unit, hmd _unit] findIf { [_x] call FUNC(isEyeProtection) }) isNotEqualTo -1
