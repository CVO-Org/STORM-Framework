#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Clouds need up to an hour to change, and STORM doesn't force them. While a storm plays here they would hardly move.
* With "Clouds: of the storm" in the list they are set at once to the overcast the storm reaches at 100 %.
* A storm without weather, or one that leaves the overcast as it is, gets the clouds of the mission start (overcast 0).
*
* Arguments:
* 0: Storm preset <STRING>
*
* Return Value:
* None
*
* Example:
* ["storm_presets_Sandstorm"] call storm_dev_fnc_feedback_clouds;
*
* Public: No
*/

params ["_name"];

if ( GET_CLOUDS isEqualTo 0 ) exitWith {};

private _overcast = 0;
private _weather = ((["CfgStorm_Presets", _name] call EFUNC(core,getPreset)) getOrDefault ["weather", createHashMap]) getOrDefault ["presets", []];
if ( _weather isNotEqualTo [] ) then {
    private _value = (["CfgStorm_EffectPresets", _weather select 0] call EFUNC(core,getPreset)) getOrDefault ["overcast", ""];
    if ( _value isEqualType 0 ) then { _overcast = _value };
};

0 setOvercast _overcast;
forceWeatherChange;
