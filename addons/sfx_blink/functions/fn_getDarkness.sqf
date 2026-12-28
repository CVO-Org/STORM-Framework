#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: how dark the lids are while squinting: as dark as the blinks of the storm, so nothing jumps between them.
*
* Arguments:
* None
*
* Return Value:
* Darkness, 1 is black <NUMBER>
*
* Example:
* [] call storm_sfx_blink_fnc_getDarkness
*
* Public: No
*/

// the storm may have ended while the eyes are still irritated: then the look of the base class
(GETMGVAR(preset,createHashMap) getOrDefault ["darkness", 0.8]) * SET(strength)
