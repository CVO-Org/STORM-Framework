#include "..\script_component.hpp"

/*
* Author: Zorn
* Opens the map, and the next click on land moves the player there. Used by the button of the dialog and at the start on a
* terrain without spots.
*
* Arguments:
* 0: Open the dialog again afterwards <BOOL> (default: true)
*
* Return Value:
* None
*
* Example:
* [] call storm_editor_fnc_mapClick
*
* Public: No
*/

params [ ["_reopen", true, [true]] ];

if ( !isNull findDisplay IDD_EDITOR ) then { (findDisplay IDD_EDITOR) closeDisplay 2 };
// one click handler at a time
if ( !isNil QGVAR(mapClick) ) then { removeMissionEventHandler ["MapSingleClick", GVAR(mapClick)] };

GVAR(mapClick) = addMissionEventHandler ["MapSingleClick", {
    params ["", "_position"];
    _thisArgs params ["_reopen"];
    if ( surfaceIsWater _position ) exitWith { hint LLSTRING(mapClick_water) };
    removeMissionEventHandler [_thisEvent, _thisEventHandler];
    GVAR(mapClick) = nil;
    (vehicle player) setPosATL [_position select 0, _position select 1, 0];
    openMap false;
    hintSilent "";
    if ( _reopen ) then { [{ [] call FUNC(open) }] call CBA_fnc_execNextFrame };
}, [_reopen]];

openMap true;
hint LLSTRING(mapClick_hint);
