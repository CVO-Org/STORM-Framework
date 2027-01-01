#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Opens the map, and the next click on land moves the player there. Used by the button of the dialog and at the start on a
* terrain without spots. There the map can't be closed without a click; from the dialog, closing it ends the click and opens the
* dialog again.
*
* Arguments:
* 0: Open the dialog again afterwards <BOOL> (default: true)
*
* Return Value:
* None
*
* Example:
* [] call storm_dev_fnc_editor_mapClick
*
* Public: No
*/

params [ ["_reopen", true, [true]] ];

if ( !isNull findDisplay IDD_EDITOR ) then { (findDisplay IDD_EDITOR) closeDisplay 2 };
// one click handler at a time
if ( !isNil QGVAR(editor_mapClick) ) then { removeMissionEventHandler ["MapSingleClick", GVAR(editor_mapClick)] };
if ( !isNil QGVAR(editor_mapClose) ) then { removeMissionEventHandler ["Map", GVAR(editor_mapClose)] };

GVAR(editor_mapClick) = addMissionEventHandler ["MapSingleClick", {
    params ["", "_position"];
    _thisArgs params ["_reopen"];
    if ( surfaceIsWater _position ) exitWith { hint LLSTRING(editor_mapClick_water) };
    removeMissionEventHandler [_thisEvent, _thisEventHandler];
    GVAR(editor_mapClick) = nil;
    if ( !isNil QGVAR(editor_mapClose) ) then { removeMissionEventHandler ["Map", GVAR(editor_mapClose)]; GVAR(editor_mapClose) = nil };
    (vehicle player) setPosATL [_position select 0, _position select 1, 0];
    openMap [false, false];
    hintSilent "";
    if ( _reopen ) then { [{ [] call FUNC(editor_open) }] call CBA_fnc_execNextFrame };
}, [_reopen]];

// closed without a click: no click later moves the player
GVAR(editor_mapClose) = addMissionEventHandler ["Map", {
    params ["_opened"];
    if ( _opened ) exitWith {};
    removeMissionEventHandler [_thisEvent, _thisEventHandler];
    GVAR(editor_mapClose) = nil;
    if ( !isNil QGVAR(editor_mapClick) ) then { removeMissionEventHandler ["MapSingleClick", GVAR(editor_mapClick)]; GVAR(editor_mapClick) = nil };
    hintSilent "";
    [{ [] call FUNC(editor_open) }] call CBA_fnc_execNextFrame;
}];
if ( !_reopen ) then { removeMissionEventHandler ["Map", GVAR(editor_mapClose)]; GVAR(editor_mapClose) = nil };

// at the start the map stays open until the click
openMap [true, !_reopen];
hint LLSTRING(editor_mapClick_hint);
