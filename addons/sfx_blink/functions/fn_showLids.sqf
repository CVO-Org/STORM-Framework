#include "..\script_component.hpp"

// seconds after which the layer is shown again, well before the game removes it (duration in RscTitles.hpp)
#define REFRESH 1

/*
* Author: Zorn
* Client: shows the lids. The layer is removed by the game 2 seconds after it was last shown, so the lids never stay if
* the timer or a blink stops.
*
* Notes:
* - storm_sfx_blink_lids holds [closure, darkness] for storm_sfx_blink_fnc_drawLids.
*
* Arguments:
* 0: How far the lids are closed, 0 open .. 1 closed <NUMBER>
* 1: Darkness of the lids, 0..1 <NUMBER>
*
* Return Value:
* None
*
* Example:
* [0.2, 0.9] call storm_sfx_blink_fnc_showLids
*
* Public: No
*/

params ["_closure", "_darkness"];

private _display = uiNamespace getVariable [QGVAR(display), displayNull];

if ( _closure <= 0 || { _darkness <= 0 } ) exitWith {
    GVAR(lids) = nil;
    if ( !isNull _display ) then { QGVAR(layer) cutText ["", "PLAIN"] };
    uiNamespace setVariable [QGVAR(display), nil];
};

GVAR(lids) = [_closure, _darkness];

if ( isNull _display || { diag_tickTime > GETMGVAR(lidsShown,0) + REFRESH } ) exitWith {
    GVAR(lidsShown) = diag_tickTime;
    // not on the map. The game divides the duration of the layer by the third value, so it has to be 1. Draws in onLoad
    QGVAR(layer) cutRsc [QGVAR(Lids), "PLAIN", 1, false];
};

[] call FUNC(drawLids);
