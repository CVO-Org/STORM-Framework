#include "..\script_component.hpp"

/*
* Author: Zorn
* Checks if the player looks through something electronic: night vision, a thermal sight, or the camera of a drone.
*
* Notes:
* - Not for Zeus, spectators, the arsenal and other cameras that CBA knows, not on the map, and not for the dead and unconscious.
*
* Arguments:
* None
*
* Return Value:
* A failure can be seen <BOOL>
*
* Example:
* [] call storm_sfx_interference_fnc_isPictureDisturbed
*
* Public: No
*/

private _unit = player;
private _followed = [] call EFUNC(core,getFollowObject);

lifeState _unit in ["HEALTHY", "INJURED"]
&& { !(_unit getVariable ["ACE_isUnconscious", false]) }
&& { !visibleMap }
&& { ([] call CBA_fnc_getActiveFeatureCamera) isEqualTo "" }
&& {
    unitIsUAV _followed
    || { _followed isEqualTo vehicle _unit && { currentVisionMode _unit > 0 } }
}
