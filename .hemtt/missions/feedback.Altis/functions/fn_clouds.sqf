/*
* Author: Zorn
* Clouds need up to an hour to change, and STORM doesn't force them. Within the 90 s of a storm they would hardly move.
* With the parameter "Clouds" on "Those of the storm" they are set at once to the overcast the storm reaches at 100 %.
* A storm without weather, or one that leaves the overcast as it is, gets the clouds of the mission start (overcast 0).
*
* Arguments:
* 0: Storm preset <STRING>
*
* Return Value:
* None
*
* Example:
* ["storm_presets_Sandstorm"] call feedback_fnc_clouds;
*
* Public: No
*/

params ["_name"];

if ( (["feedback_clouds", 1] call BIS_fnc_getParamValue) isEqualTo 0 ) exitWith {};

private _overcast = 0;
private _weather = ((["CfgStorm_Presets", _name] call storm_core_fnc_getPreset) getOrDefault ["weather", createHashMap]) getOrDefault ["presets", []];
if ( _weather isNotEqualTo [] ) then {
    private _value = (["CfgStorm_EffectPresets", _weather select 0] call storm_core_fnc_getPreset) getOrDefault ["overcast", ""];
    if ( _value isEqualType 0 ) then { _overcast = _value };
};

0 setOvercast _overcast;
forceWeatherChange;
