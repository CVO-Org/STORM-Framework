#include "..\script_component.hpp"

/*
* Author: Zorn
* Any machine, every HEARD_TICK seconds: tells the server where the units of this machine have made noise since the last time,
* as points per cell of the map. The server adds them to what the places remember, see storm_fx_avifauna_fnc_addCells.
*
* Arguments:
* None
*
* Return Value:
* Something was sent <BOOL>
*
* Example:
* [] call storm_fx_avifauna_fnc_sendCells
*
* Public: No
*/

private _heard = GVAR(heard);
if ( count _heard isEqualTo 0 ) exitWith { false };

GVAR(heard) = createHashMap;
[QGVAR(heard), toArray _heard] call CBA_fnc_serverEvent;
true
