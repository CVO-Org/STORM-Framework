#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns the direction the strikes of a slot come from right now.
*
* Arguments:
* 0: Values of this moment, from storm_sfx_lightning_fnc_getArea <HASHMAP>
* 1: Side: 1 where the storm comes from, -1 after it has passed over the players <NUMBER>
* 2: Direction for calm weather <NUMBER>
* 3: Wind, where it blows to <ARRAY> (default: wind)
*
* Return Value:
* Degrees, 0 north and 90 east. -1 for all around <NUMBER>
*
* Example:
* [_now, 1, 45] call storm_sfx_lightning_fnc_getHeading
*
* Public: No
*/

params ["_now", "_side", "_calm", ["_wind", wind]];

private _heading = switch ( _now get "directionmode" ) do {
    // the storm comes from where the wind comes from. Without wind it keeps the last direction
    case 1: { [_calm, ((_wind select 0) atan2 (_wind select 1)) + 180] select (vectorMagnitude _wind >= WIND_LEAST) };
    case 2: { _now get "direction" };
    default { -1 };
};
if ( _heading < 0 || { (_now get "spread") >= 360 } ) exitWith { -1 };

if ( _side < 0 ) then { _heading = _heading + 180 };
(_heading + 360) mod 360
