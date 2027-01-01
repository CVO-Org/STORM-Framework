#include "..\script_component.hpp"

/*
* Author: Zorn
* Client, in every run of the loop: keeps all plumes together below PLUMES_RATE_MAX. Above it, all of them get thinner by the same
* factor. That only happens when several groups of players are near the camera.
*
* Arguments:
* 0: What is shown, see storm_sfx_blowing_fnc_startPlume <ARRAY>
*
* Return Value:
* None
*
* Example:
* [_plumes] call storm_sfx_blowing_fnc_thinPlumes
*
* Public: No
*/

params ["_plumes"];

private _rate = 0;
{ _rate = _rate + 1 / (_x select 2) } forEach _plumes;
private _factor = (_rate / PLUMES_RATE_MAX) max 1;

{
    _x params ["_source", "", "_interval", "_now"];
    private _wanted = _interval * _factor;
    if ( _wanted isEqualTo _now ) then { continue };
    _source setDropInterval _wanted;
    _x set [3, _wanted];
} forEach _plumes;
