#include "..\script_component.hpp"

/*
* Author: Zorn
* Checks if the player sees the world through the eyes of their own unit, and is awake.
*
* Notes:
* - Not for Zeus, also not while they control a unit, and not for spectators, drones, the arsenal and other cameras that CBA knows.
* - Not while the map is open, nobody would see the blink.
* - Whether the eyes are protected is checked by storm_core_fnc_isExposed.
*
* Arguments:
* None
*
* Return Value:
* The player can blink <BOOL>
*
* Example:
* [] call storm_sfx_blink_fnc_canBlink
*
* Public: No
*/

private _unit = player;

lifeState _unit in ["HEALTHY", "INJURED"]
&& { !(_unit getVariable ["ACE_isUnconscious", false]) }
&& { !visibleMap }
&& { ([] call CBA_fnc_getActiveFeatureCamera) isEqualTo "" }
&& { ([] call EFUNC(core,getFollowObject)) isEqualTo vehicle _unit }
// playable Zeus and spectator slots
&& { getNumber (configOf _unit >> "isPlayableLogic") isNotEqualTo 1 }
