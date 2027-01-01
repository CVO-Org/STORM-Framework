#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The values of an effect preset as the base storm of the dialog uses it: with the entries that the storm changes, like fog_viewDistance.
* The rows of the effects area start from them.
*
* Arguments:
* 0: Effect preset <STRING>
*
* Return Value:
* Values, as from storm_core_fnc_loadClass <HASHMAP>
*
* Example:
* ["storm_fx_fog_Default"] call storm_dev_fnc_editor_presetValues
*
* Public: No
*/

params [ ["_preset", "", [""]] ];

private _values = +(["CfgStorm_EffectPresets", _preset] call EFUNC(core,loadClass));
private _base = (uiNamespace getVariable [EDITOR_SETTINGS, createHashMap]) getOrDefault ["base", ""];
{
    _values merge [(_y get "values") getOrDefault [toLowerANSI _preset, createHashMap], true];
} forEach ([_base] call FUNC(editor_baseEffects));
_values
