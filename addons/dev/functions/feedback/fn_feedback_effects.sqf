#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The effects a storm really uses, if they are loaded. New ones appear by themselves,
* with their class name until they have a text in the list below.
*
* Without the AI: there is no enemy in this mission to rate it with.
*
* Arguments:
* 0: Storm <STRING>
*
* Return Value:
* [effect class, text] per effect, sorted by class <ARRAY>
*
* Example:
* ["Sandstorm"] call storm_dev_fnc_feedback_effects;
*
* Public: No
*/

// effects that can't be rated here, in lower case
#define NOT_RATED ["ai_skill"]

params ["_name"];

private _effects = values ([_name] call EFUNC(core,getStormSlots)) apply { toLowerANSI (_x select 0) };
_effects = (_effects arrayIntersect _effects) - NOT_RATED;
_effects sort true;

private _texts = createHashMapFromArray [
    ["weather", LLSTRING(feedback_effect_weather)],
    ["wind", LLSTRING(feedback_effect_wind)],
    ["fog", LLSTRING(feedback_effect_fog)],
    ["particle", LLSTRING(feedback_effect_particle)],
    ["sound", LLSTRING(feedback_effect_sound)],
    ["post", LLSTRING(feedback_effect_post)],
    ["blink", LLSTRING(feedback_effect_blink)],
    ["lightning", LLSTRING(feedback_effect_lightning)],
    ["interference", LLSTRING(feedback_effect_interference)]
];
_effects apply { [_x, _texts getOrDefault [toLowerANSI _x, _x]] }
