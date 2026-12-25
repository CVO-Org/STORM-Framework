#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: moves the two lids of the layer to storm_sfx_blink_lids. At 1 they meet, the upper one comes further down.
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
private _height = safeZoneH * LID_HEIGHT;

// the lids keep their size and slide in, so their edge is always equally soft. At 1 the lines of both are at the same height
{
    _x params ["_idc", "_meet", "_isTop"];
    private _visible = safeZoneH * (_closure min 1) * (_meet + LID_HEIGHT * (1 - LID_LINE));
    private _control = _display displayCtrl _idc;
    _control ctrlSetPosition [safeZoneXAbs, [safeZoneY + safeZoneH - _visible, safeZoneY + _visible - _height] select _isTop, safeZoneWAbs, _height];
    _control ctrlSetTextColor [1, 1, 1, _darkness];
    _control ctrlCommit 0;
} forEach [ [1, LID_MEET, true], [2, 1 - LID_MEET, false] ];
