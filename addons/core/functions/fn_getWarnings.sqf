#include "..\script_component.hpp"

/*
* Author: Zorn
* Collects the warnings of all effects for a storm, before it is requested: what can't work as expected, for example snow without
* clouds. Nothing is shown or changed here.
*
* Notes:
* - Can be called on any machine, and in the editor. The texts are in the language of this machine.
* - In multiplayer, call it on a client: the clouds of the server can be far ahead of what players see.
*
* Arguments:
* 0: Storm preset, not case-sensitive <STRING>
* 1: Duration of the transition in seconds <NUMBER>
* 2: Intensity, 0..1 <NUMBER>
* 3: Overcast before the transition <NUMBER> (default: overcast of this machine)
* 4: Effect presets that are used instead of those of the same effect in the storm <ARRAY> (default: [])
* 5: Slots of the storm, if storm_core_fnc_getStormSlots has already found them: it writes a log line for each preset that can't be
*    used <HASHMAP> (default: found here)
*
* Return Value:
* Texts, empty if everything is fine <ARRAY>
*
* Example:
* ["storm_presets_SnowStorm", 600, 0.75] call storm_core_fnc_getWarnings
*
* Public: Yes
*/

params [ ["_storm", "", [""]], ["_duration", 0, [0]], ["_intensity", 0, [0]], ["_overcast", overcast, [0]], ["_effectPresets", [], [[]]], "_slots" ];

if ( isNil "_slots" ) then { _slots = [_storm, _effectPresets] call FUNC(getStormSlots) };

private _warnings = [];

{
    _y params ["_effect", "_effectPreset", "_coef"];

    private _target = (_intensity * _coef) max 0 min 1;
    if ( _target isEqualTo 0 ) then { continue };

    private _texts = [_effect, "getwarnings", [_effectPreset, _target, _duration, _overcast]] call FUNC(callEffect);
    if ( !isNil "_texts" ) then { _warnings append _texts };
} forEach _slots;

_warnings
