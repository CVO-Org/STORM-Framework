#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Loads the editor on another terrain, with playScriptedMission. See "Terrain change" in extras\design\DESIGN.md.
*
* Notes:
* - Asks first: the storm and the position are lost. The settings of the dialog (uiNamespace) and the library (profile) stay.
* - On the new terrain the code runs in an empty mission: it creates the player and starts the editor there. The player starts at
*   the first spot of the terrain, or picks the start on the map if it has none.
* - Tested 2026-12-22: playScriptedMission, then close every display except #0, then failMission "END1".
*
* Arguments:
* 0: worldName <STRING>, or the list of terrains of the dialog <CONTROL>
* 1: Ask first <BOOL> (default: true). Only used with a name
*
* Return Value:
* Terrain change is started <BOOL>
*
* Example:
* ["Stratis"] call storm_dev_fnc_editor_changeTerrain
*
* Public: No
*/

params [ ["_world", "", ["", controlNull, 0]], ["_ask", true, [true, 0]] ];

if ( _world isEqualType controlNull ) then { _world = _world lbData lbCurSel _world; _ask = true };
if ( !(_world isEqualType "") || { _world isEqualTo "" } || { _world == worldName } ) exitWith { false };
if ( ([] call FUNC(editor_terrains)) findIf { (_x select 0) == _world } isEqualTo -1 ) exitWith { false };

[_world, _ask isEqualTo true] spawn {
    params ["_world", "_ask"];
    if ( _ask && { !([format [LLSTRING(editor_terrain_ask), _world], LLSTRING(editor_terrain), true, true, findDisplay IDD_EDITOR] call BIS_fnc_guiMessage) } ) exitWith {};
    // the dialog's tab stays, the storm doesn't
    GVAR(editor_running) = nil;
    playScriptedMission [_world, {
        private _unit = (createGroup [west, true]) createUnit ["B_Soldier_F", [worldSize / 2, worldSize / 2, 0], [], 0, "NONE"];
        selectPlayer _unit;
        private _spots = [] call storm_dev_fnc_editor_spots;
        if ( _spots isNotEqualTo [] ) then {
            (_spots select 0) params ["", "_position", "_direction"];
            _unit setPosATL _position;
            _unit setDir _direction;
        };
        [true] call storm_dev_fnc_editor_init;
    }, missionConfigFile, true];
    { if ( _x isNotEqualTo findDisplay 0 ) then { _x closeDisplay 2 } } forEach allDisplays;
    failMission "END1";
};
true
