#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns the effect and the slot of an effect preset. Writes a log line if the preset can't be used.
* The slot comes from the preset, then from the effect. Without either it is <effect>_<preset>, so the preset is stackable.
*
* Arguments:
* 0: Effect preset, not case-sensitive <STRING>
*
* Return Value:
* [effect, slot ID, effect preset] with the names as written in the config, a configured slot is lower case. Empty if the preset is unknown, a base class
* or its effect isn't loaded <ARRAY>
*
* Example:
* ["storm_fx_particle_Snow"] call storm_core_fnc_resolveEffectPreset
*
* Public: Yes
*/

params [ ["_name", "", [""]] ];

private _preset = ["CfgStorm_EffectPresets", _name] call FUNC(getPreset);
if ( count _preset isEqualTo 0 ) exitWith { [] };

private _effectName = _preset getOrDefault ["effect", ""];
if ( _effectName isEqualTo "" ) exitWith {
    WARNING_1("Effect preset '%1' skipped: it has no 'effect' entry",_name);
    []
};

private _effect = ["CfgStorm_Effects", _effectName] call FUNC(loadClass);
if ( count _effect isEqualTo 0 ) exitWith {
    WARNING_2("Effect preset '%1' skipped: its effect '%2' is not loaded",_name,_effectName);
    []
};

// names as in the config, so different spellings lead to the same slot
_name = _preset get "classname";
_effectName = _effect get "classname";

private _slot = _preset getOrDefault ["slot", ""];
if ( _slot isEqualTo "" ) then { _slot = _effect getOrDefault ["slot", ""] };
_slot = toLowerANSI _slot;
if ( _slot isEqualTo "" ) then { _slot = format [ "%1_%2", _effectName, _name ] };

[_effectName, _slot, _name]
