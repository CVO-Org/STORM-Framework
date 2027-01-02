#include "..\script_component.hpp"

#include "initSettings.inc.sqf"


// Server: all flocks it knows, id -> flock, also those that no player is near right now, see storm_fx_avifauna_fnc_addFlock
if ( isServer ) then {
    GVAR(record) = createHashMap;
    // The fright of the places, [column, row] of a cell -> [points, time], see storm_fx_avifauna_fnc_getFright
    GVAR(cells) = createHashMap;
    // The retreat of the flocks of an area, [column, row] of the cell of their home -> [plant, [perch ASL, height]]
    GVAR(retreats) = createHashMap;
    // The storms that run, slot ID -> [effect preset, values, intensity], see storm_fx_avifauna_fnc_apply
    GVAR(storms) = createHashMap;

    // How storm_core_placement_fnc_selectPlaces finds a place for a flock, and whether a flock still has its plant. "findPlants"
    // is the search for a free plant alone, which a flock that takes off uses too
    GVAR(definition) = createHashMapFromArray [
        ["findPlaces", { _this call FUNC(findPlaces) }],
        ["findPlants", { _this call FUNC(findPlants) }],
        ["isValid",    {
            params ["_plant", "_id"];
            !isNull _plant && { damage _plant < 1 } && { _id in GVAR(record) }
        }]
    ];
};

// Server: what frightens the birds
if ( isServer ) then {
    // a lightning strike and an impact of debris, which the effects raise in core, and an earthquake of ZEN, which core passes on
    [QEGVAR(core,noise), {
        params ["_position", "_kind", ["_strength", 0]];
        if ( count GVAR(record) isEqualTo 0 ) exitWith {};
        // the ground shakes everywhere, and every player who feels it tells about it
        if ( _kind isEqualTo "earthquake" ) exitWith { [_position, _strength] call FUNC(quake) };
        [_position, _kind] call FUNC(disturb);
    }] call CBA_fnc_addEventHandler;

    // a shot or an explosion that a flock notices, from the machine of the shooter. The places come with the next one
    [QGVAR(noise), {
        params ["_position", "_cause", ["_direction", []]];
        [_position, _cause, _direction, false] call FUNC(disturb);
    }] call CBA_fnc_addEventHandler;
    [QGVAR(heard), { _this call FUNC(addCells) }] call CBA_fnc_addEventHandler;
};

// The server turned the birds on for the first time. A machine that joins later gets this too
[QGVAR(start), {
    [] call FUNC(startNoise);
    [] call FUNC(startClient);
}] call CBA_fnc_addEventHandler;

// A flock takes off, with its value, see storm_fx_avifauna_fnc_takeOff
if ( hasInterface ) then {
    [QGVAR(takeOff), { _this call FUNC(showTakeOff) }] call CBA_fnc_addEventHandler;
};
