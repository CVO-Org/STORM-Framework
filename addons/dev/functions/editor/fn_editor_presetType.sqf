#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Which type of an effect with types an effect preset belongs to, for example blur of postProcessing. A storm takes one effect preset per type.
*
* Arguments:
* 0: Effect, as in CfgStorm_Effects <STRING>
* 1: Effect preset <STRING>
*
* Return Value:
* Type as in the definition of the effect, empty if the effect has no types or none fits <STRING>
*
* Example:
* ["post", "storm_presets_DB_20"] call storm_dev_fnc_editor_presetType
*
* Public: No
*/

params [ ["_effect", "", [""]], ["_preset", "", [""]] ];

private _types = (["CfgStorm_Effects", _effect] call EFUNC(core,loadClass)) getOrDefault ["types", []];
// the name of the type is a part of the one that the engine uses: blur and DynamicBlur
private _type = toLowerANSI ((["CfgStorm_EffectPresets", _preset] call EFUNC(core,loadClass)) getOrDefault ["type", ""]);
(_types select { toLowerANSI _x in _type }) param [0, ""]
