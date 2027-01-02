#include "..\script_component.hpp"

#include "initSettings.inc.sqf"


// Server: all flocks it knows, id -> flock, also those that no player is near right now, see storm_fx_avifauna_fnc_addFlock
if ( isServer ) then {
    GVAR(record) = createHashMap;

    // How storm_core_placement_fnc_selectPlaces finds a plant for a new flock, and whether a flock still has its plant
    GVAR(definition) = createHashMapFromArray [
        ["findPlaces", { _this call FUNC(findPlants) }],
        ["isValid",    {
            params ["_plant", "_id"];
            !isNull _plant && { damage _plant < 1 } && { _id in GVAR(record) }
        }]
    ];
};

// The server turned the birds on for the first time. A machine that joins later gets this too
if ( hasInterface ) then {
    [QGVAR(start), { [] call FUNC(startClient) }] call CBA_fnc_addEventHandler;
};
