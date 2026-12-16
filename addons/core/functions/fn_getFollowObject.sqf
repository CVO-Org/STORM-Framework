#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns the object that client effects follow: the player's unit or the vehicle it is in.
* Effects ask for it every time instead of using the player, so that other views can be added in one place.
*
* Arguments:
* None
*
* Return Value:
* Object to take position and velocity from, objNull if there is none <OBJECT>
*
* Example:
* private _position = getPosASL (call storm_core_fnc_getFollowObject)
*
* Public: Yes
*/

vehicle player
