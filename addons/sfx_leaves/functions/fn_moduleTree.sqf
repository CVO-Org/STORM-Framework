#include "..\script_component.hpp"

// metres from the module in which the nearest plant is taken
#define SEARCH_RADIUS 15

/*
* Author: Zorn
* Function of the modules that give one tree falling leaves.
* - Eden (storm_sfx_leaves_Tree): on the server, when the module is activated. A synchronised object comes first,
*   otherwise the plant of the terrain nearest to the module. Preset, intensity and duration come from the attributes.
* - Zeus (storm_sfx_leaves_Tree_Breeze, _Storm): on the machine of the Zeus. The nearest plant gets the preset of the
*   module until the mission ends. The module stays at the tree: when a Zeus deletes it, the leaves stop. If the plant
*   already has leaves of a module, they are taken away together with both modules.
*
* Arguments:
* 0: Module <OBJECT>
* 1: Synchronised units <ARRAY>
* 2: Activated <BOOL>
*
* Return Value:
* None
*
* Example:
* [_logic, [], true] call storm_sfx_leaves_fnc_moduleTree
*
* Public: No
*/

params ["_logic", "", ["_activated", true]];

if ( !local _logic || { !_activated } ) exitWith {};

private _synced = (synchronizedObjects _logic) select { !(_x isKindOf "Logic") && { !(_x isKindOf "EmptyDetector") } };
private _tree = _synced param [0, objNull];
if ( isNull _tree ) then {
    _tree = (nearestTerrainObjects [getPosATL _logic, ["TREE", "SMALL TREE", "BUSH"], SEARCH_RADIUS, true, true]) param [0, objNull];
};

private _zeusPreset = getText (configOf _logic >> QGVAR(preset));

// Zeus
if ( _zeusPreset isNotEqualTo "" ) exitWith {
    if ( isNull _tree ) then {
        [objNull, LLSTRING(module_noTree)] call BIS_fnc_showCuratorFeedbackMessage;
        deleteVehicle _logic;
    } else {
        // shows the Zeus which plant it is
        _logic setPosATL getPosATL _tree;
        [QGVAR(toggleTree), [_tree, _zeusPreset, _logic]] call CBA_fnc_serverEvent;
    };
};

// Eden
if ( isNull _tree ) exitWith {
    WARNING_1("Module at %1: there is no tree within 15 m and none is synchronised",getPosATL _logic);
};

private _duration = _logic getVariable ["Duration", 0];
[
    _tree,
    _logic getVariable ["Preset", QGVAR(Breeze)],
    _logic getVariable ["Intensity", 1],
    [-1, _duration] select (_duration > 0),
    _logic
] call FUNC(addTree);
