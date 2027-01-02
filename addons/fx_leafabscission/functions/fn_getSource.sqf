#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: which preset picks the trees right now. The storm can want leaves through its slot, and the background setting through the wind.
* The one with the most trees counts, see storm_core_fnc_getSource.
*
* Arguments:
* None
*
* Return Value:
* [effect preset, values, intensity], empty if nothing wants leaves <ARRAY>
*
* Example:
* [] call storm_fx_leafabscission_fnc_getSource
*
* Public: No
*/

private _background = [[], [QGVAR(Wind), [QGVAR(Wind)] call FUNC(getValues)]] select GETMGVAR(set_background,false);
[values GETMGVAR(slots,createHashMap), "maxtrees", _background] call EFUNC(core,getSource)
