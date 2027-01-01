#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Name of an effect for the dialog: displayName of the effect class if it has one, then the text of the editor, then the class name.
* An effect of another mod can bring its own name with displayName in CfgStorm_Effects.
*
* Arguments:
* 0: Effect, class in CfgStorm_Effects <STRING>
*
* Return Value:
* Name <STRING>
*
* Example:
* ["fog"] call storm_dev_fnc_editor_effectName
*
* Public: No
*/

params [ ["_effect", "", [""]] ];

private _name = getText (configFile >> "CfgStorm_Effects" >> _effect >> "displayName");
if ( _name isNotEqualTo "" ) exitWith { _name };

private _key = format ["STR_storm_dev_editor_effect_%1", _effect];
if ( isLocalized _key ) exitWith { localize _key };

_effect
