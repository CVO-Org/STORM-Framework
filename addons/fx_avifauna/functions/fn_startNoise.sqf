#include "..\script_component.hpp"

/*
* Author: Zorn
* Any machine: starts to listen for what frightens the birds, once. The server asks for it when the birds are turned on for the
* first time, and a machine that joins later gets the same message. Before that no handler of the birds is on any unit.
*
* Notes:
* - Shots and explosions: every man gets the handlers, and each machine reports the shots of its own units, see
*   storm_fx_avifauna_fnc_handleFired.
* - A vehicle that blows up: the server sees it by itself.
* - Lightning and debris come from the effects through storm_core_noise, vehicles and aircraft nearby from the run of the server.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_fx_avifauna_fnc_startNoise
*
* Public: No
*/

if ( GETMGVAR(isListening,false) ) exitWith {};
GVAR(isListening) = true;

// ammunition -> it explodes
GVAR(ammo) = createHashMap;
// the noise of the units of this machine since it was sent last, [column, row] of a cell -> points
GVAR(heard) = createHashMap;

["CAManBase", "FiredMan", { _this call FUNC(handleFired) }] call CBA_fnc_addClassEventHandler;
// a unit that Zeus controls only has this one
["CAManBase", "Fired", { _this call FUNC(handleFired) }] call CBA_fnc_addClassEventHandler;

[{ [] call FUNC(sendCells) }, HEARD_TICK] call CBA_fnc_addPerFrameHandler;

if ( isServer ) then {
    addMissionEventHandler ["EntityKilled", {
        params ["_entity", "", "", "_useEffects"];
        if (
            _useEffects
            && { count GVAR(record) > 0 }
            && { _entity isKindOf "LandVehicle" || { _entity isKindOf "Air" } || { _entity isKindOf "Ship" } }
        ) then {
            [getPosASL _entity, "explosion"] call FUNC(disturb);
        };
    }];
};
