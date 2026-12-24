#include "..\script_component.hpp"

// crew list and sling load are no electronics
#define ELECTRONIC ["MinimapDisplayComponent", "SensorsDisplayComponent", "UAVFeedDisplayComponent", "TransportFeedDisplayComponent"]

/*
* Author: Zorn
* Turns off GPS, sensors and camera pictures in the two panels of the seat of the player, and remembers what was on.
*
* Notes:
* - Components that are already off, for example by the mission, are left alone. So openPanels does not turn them on.
*
* Arguments:
* None
*
* Return Value:
* A panel was open and is closed now <BOOL>
*
* Example:
* [] call storm_sfx_interference_fnc_closePanels
*
* Public: No
*/

private _vehicle = objectParent player;
private _target = player;
if ( !isNull _vehicle ) then {
    private _turret = [_vehicle unitTurret player, [-1]] select (driver _vehicle isEqualTo player);
    if ( _turret isNotEqualTo [] ) then { _target = [_vehicle, _turret] };
};

private _panels = [];
private _isNoticed = false;
{
    private _panel = _x;
    (infoPanel _panel) params [["_openClass", ""], ["_openType", ""]];
    private _wasOpen = _openType in ELECTRONIC;

    private _classes = (_target infoPanelComponents _panel) select {
        (_x select 1) in ELECTRONIC && { _target infoPanelComponentEnabled [_panel, _x select 0] }
    } apply { _x select 0 };
    { _target enableInfoPanelComponent [_panel, _x, false] } forEach _classes;

    if ( _wasOpen && { _openClass in _classes } ) then { _isNoticed = true } else { _openClass = "" };
    _panels pushBack [_panel, _classes, _openClass];
} forEach ["left", "right"];

GVAR(failure) set ["panels", [_target, _panels]];

_isNoticed
