#include "..\script_component.hpp"

/*
* Author: Zorn
* Checks if an item protects the eyes in a storm. The first of these that gives an answer counts:
* 1. The list in the CBA settings, for missions and servers.
* 2. storm_core_eyeProtection in the class of the item, 1 or 0, for mods.
* 3. ACE_Protection in the class of the item. ACE uses it for dust, and has it for goggles and some helmets.
* 4. Armour for the face, which closed helmets have.
*
* Arguments:
* 0: Class in CfgGlasses or CfgWeapons, "" for none <STRING>
*
* Return Value:
* The item protects the eyes <BOOL>
*
* Example:
* ["G_Combat"] call storm_core_fnc_isEyeProtection
*
* Public: Yes
*/

params [ ["_item", "", [""]] ];

if ( _item isEqualTo "" ) exitWith { false };

// also takes a list with quotes and brackets, as copied from a script
private _listed = toLowerANSI SET(eyeProtection) splitString (", []'""" + toString [9, 10, 13]);
if ( toLowerANSI _item in _listed ) exitWith { true };

private _config = configFile >> "CfgGlasses" >> _item;
if !( isClass _config ) then { _config = configFile >> "CfgWeapons" >> _item };

private _own = _config >> QGVAR(eyeProtection);
if ( isNumber _own ) exitWith { getNumber _own > 0 };

getNumber (_config >> "ACE_Protection") > 0
|| { getNumber (_config >> "ItemInfo" >> "HitpointsProtectionInfo" >> "Face" >> "armor") > 0 }
