#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: what irritates the eyes right now, and which preset sets the look of the blinks. The storm drives it through its slot, the
* background setting through the wind. The one that irritates faster counts, see storm_core_fnc_getSource.
*
* Arguments:
* None
*
* Return Value:
* [effect preset, values, intensity], empty if nothing irritates the eyes <ARRAY>
*
* Example:
* [] call storm_sfx_blink_fnc_getSource
*
* Public: No
*/

private _background = [[], [QGVAR(Wind), [QGVAR(Wind)] call FUNC(getValues)]] select SET(background);
[values GETMGVAR(slots,createHashMap), "irritation", _background] call EFUNC(core,getSource)
