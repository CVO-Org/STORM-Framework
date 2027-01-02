#include "..\script_component.hpp"

/*
* Author: Zorn
* Client, in every run of the loop: all sources together drop at most MAX_DROPS leaves per second. Above that, every interval is
* stretched by the same factor.
*
* Arguments:
* 0: Trees with leaves, "shown" of storm_core_placement_fnc_register. The data is what storm_fx_leafabscission_fnc_createSources returns <HASHMAP>
*
* Return Value:
* False: nothing else keeps the loop alive <BOOL>
*
* Example:
* [_shown] call storm_fx_leafabscission_fnc_limitDrops
*
* Public: No
*/

params ["_shown"];

private _all = [];
{ _all append (_y select 1) } forEach _shown;
private _drops = 0;
{ _drops = _drops + 1 / (_x select 1) } forEach _all;
private _stretch = (_drops / MAX_DROPS) max 1;
{ (_x select 0) setDropInterval ((_x select 1) * _stretch) } forEach _all;

false
