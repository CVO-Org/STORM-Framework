#include "..\script_component.hpp"

/*
* Author: Zorn
* Turns on what storm_sfx_interference_fnc_closePanels has turned off, and opens the panels that were open.
*
* Arguments:
* 0: What closePanels has stored, or an empty array <ARRAY>
*
* Return Value:
* None
*
* Example:
* [storm_sfx_interference_failure get "panels"] call storm_sfx_interference_fnc_openPanels
*
* Public: No
*/

params ["_stored"];

if ( _stored isEqualTo [] ) exitWith {};

_stored params ["_target", "_panels"];
private _object = if ( _target isEqualType [] ) then { _target select 0 } else { _target };
if ( isNull _object ) exitWith {};

{
    _x params ["_panel", "_classes", "_openClass"];
    { _target enableInfoPanelComponent [_panel, _x, true] } forEach _classes;

    // only if the player is still there and has not opened something else
    if (
        _openClass isNotEqualTo ""
        && { _object in [player, objectParent player] }
        && { (infoPanel _panel) param [1, ""] isEqualTo "EmptyDisplayComponent" }
    ) then {
        setInfoPanel [_panel, _openClass];
    };
} forEach _panels;
