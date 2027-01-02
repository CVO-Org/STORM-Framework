#include "..\script_component.hpp"

/*
* Author: Zorn
* Function of the modules that let crows circle, see storm_fx_avifauna_fnc_addCircle.
* - Eden (storm_fx_avifauna_Circle): on the server, when the module is activated. Over a synchronised unit, vehicle or
*   object, otherwise over the place of the module. Birds and minutes come from the attributes: 0 birds is 6 to 12 by chance,
*   0 minutes is as long as the module exists.
* - Zeus (storm_fx_avifauna_Circle_Zeus): on the machine of the Zeus. Over the unit or vehicle the module is placed on,
*   otherwise over its place. The module stays: when a Zeus deletes it, the crows fly to a plant nearby. When something drives
*   the crows away, the module goes too.
*
* Notes:
* - The game attaches a module with curatorCanAttach = 1 to what it is placed on, and leaves the object in the variable
*   "bis_fnc_curatorAttachObject_object" of the module. That happens around the time this function runs, so it looks one
*   frame later.
* - Modules run while the mission is still loading. The crows of Eden come when the mission runs.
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
* [_logic, [], true] call storm_fx_avifauna_fnc_moduleCircle
*
* Public: No
*/

params ["_logic", "", ["_activated", true]];

if ( !local _logic || { !_activated } ) exitWith {};

// Zeus
if ( getNumber (configOf _logic >> QGVAR(isZeus)) > 0 ) exitWith {
    [{
        params ["_logic"];
        if ( isNull _logic ) exitWith {};
        private _target = _logic getVariable ["bis_fnc_curatorAttachObject_object", attachedTo _logic];
        [QGVAR(addCircle), [[_target, getPosASL _logic] select (isNull _target), 0, -1, _logic, "module"]] call CBA_fnc_serverEvent;
    }, [_logic]] call CBA_fnc_execNextFrame;
};

// Eden
private _synced = (synchronizedObjects _logic) select { !(_x isKindOf "Logic") && { !(_x isKindOf "EmptyDetector") } };
private _target = _synced param [0, objNull];
private _minutes = _logic getVariable ["Time", 0];
[
    { CBA_missionTime > 0 },
    { _this call FUNC(addCircle) },
    [[_target, getPosASL _logic] select (isNull _target), _logic getVariable ["Count", 0], [-1, 60 * _minutes] select (_minutes > 0), _logic, "module"]
] call CBA_fnc_waitUntilAndExecute;
