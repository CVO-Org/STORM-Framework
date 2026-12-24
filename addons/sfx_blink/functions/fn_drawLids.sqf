#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: moves the two lids of the layer to storm_sfx_blink_lids. Each lid covers half the closure: at 1 they meet.
* Also called by the layer when it is shown, so it never appears with open lids for a frame.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_sfx_blink_fnc_drawLids
*
* Public: No
*/

private _display = uiNamespace getVariable [QGVAR(display), displayNull];
if ( isNull _display ) exitWith {};

GETMGVAR(lids,[ARR_2(0,0)]) params ["_closure", "_darkness"];
private _height = safeZoneH * (_closure min 1) / 2;

{
    _x params ["_idc", "_y"];
    private _control = _display displayCtrl _idc;
    _control ctrlSetPosition [safeZoneXAbs, _y, safeZoneWAbs, _height];
    _control ctrlSetBackgroundColor [0, 0, 0, _darkness];
    _control ctrlCommit 0;
} forEach [ [1, safeZoneY], [2, safeZoneY + safeZoneH - _height] ];
