#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Loads the scenario on another terrain, the same way as storm_dev_fnc_editor_changeTerrain. See "Terrain change" in extras\design\DESIGN.md.
* The ratings are in the profile, time of day and clouds in uiNamespace, so all of them stay.
*
* Arguments:
* 0: List of terrains <CONTROL>
*
* Return Value:
* None
*
* Example:
* [_control] spawn storm_dev_fnc_feedback_changeTerrain;
*
* Public: No
*/

params ["_ctrl"];

private _world = _ctrl lbData lbCurSel _ctrl;
if ( _world isEqualTo "" || { _world == worldName } ) exitWith {};

private _sure = [format [LLSTRING(feedback_terrain_ask), _ctrl lbText lbCurSel _ctrl], LLSTRING(feedback_terrain), true, true, ctrlParent _ctrl] call BIS_fnc_guiMessage;
if ( isNull _ctrl ) exitWith {};
if !( _sure ) exitWith {
    for "_i" from 0 to (lbSize _ctrl - 1) do {
        if ( _ctrl lbData _i == worldName ) then { _ctrl lbSetCurSel _i };
    };
};

// on the new terrain this runs in an empty mission without a player
playScriptedMission [_world, {
    private _unit = (createGroup [civilian, true]) createUnit ["C_man_1", [worldSize / 2, worldSize / 2, 0], [], 0, "NONE"];
    selectPlayer _unit;
    [] spawn storm_dev_fnc_feedback_run;
}, missionConfigFile, true];
{ if ( _x isNotEqualTo findDisplay 0 ) then { _x closeDisplay 2 } } forEach allDisplays;
failMission "END1";
