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
    // The zones in which the server puts no flock by itself, see storm_fx_avifauna_fnc_isBlocked
    GVAR(zones) = [];
    // The helper objects that the server made for the flocks of scripts, id of the flock -> helper, and the Zeuses that have
    // got them already, see storm_fx_avifauna_fnc_updateHelpers
    GVAR(helpers) = createHashMap;
    GVAR(curators) = [];
    // The places that had crows over their fallen, positions ASL, see storm_fx_avifauna_fnc_updateFallen
    GVAR(fallen) = [];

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

// Server: the script functions, called on another machine, and the modules of a Zeus
if ( isServer ) then {
    [QGVAR(addTree), { _this call FUNC(addTree) }] call CBA_fnc_addEventHandler;
    [QGVAR(removeTree), { _this call FUNC(removeTree) }] call CBA_fnc_addEventHandler;
    [QGVAR(toggleTree), { _this call FUNC(toggleTree) }] call CBA_fnc_addEventHandler;
    [QGVAR(scare), { _this call FUNC(scare) }] call CBA_fnc_addEventHandler;
    [QGVAR(removeFlocks), { _this call FUNC(removeFlocks) }] call CBA_fnc_addEventHandler;
    [QGVAR(addCircle), { _this call FUNC(addCircle) }] call CBA_fnc_addEventHandler;
    [QGVAR(removeCircle), { _this call FUNC(removeCircle) }] call CBA_fnc_addEventHandler;

    // the module of a Zeus, who is told when there was no flock to scare
    [QGVAR(scareZeus), {
        params ["_position", "_owner"];
        if ( !([_position] call FUNC(scare)) ) then {
            [QGVAR(feedback), [LSTRING(module_noFlock)], _owner] call CBA_fnc_ownerEvent;
        };
    }] call CBA_fnc_addEventHandler;
};

// A message for the Zeus of this machine, as the key of a text
if ( hasInterface ) then {
    [QGVAR(feedback), {
        params ["_text"];
        [objNull, localize _text] call BIS_fnc_showCuratorFeedbackMessage;
    }] call CBA_fnc_addEventHandler;
};

// The server turned the birds on for the first time. A machine that joins later gets this too
[QGVAR(start), {
    [] call FUNC(startNoise);
    [] call FUNC(startClient);
}] call CBA_fnc_addEventHandler;

// A flock takes off, with its value, see storm_fx_avifauna_fnc_takeOff: its sounds and its birds
if ( hasInterface ) then {
    // The flocks whose birds this machine shows, name of the flock -> show, see storm_fx_avifauna_fnc_showFlight
    GVAR(shows) = createHashMap;

    [QGVAR(takeOff), {
        _this call FUNC(showTakeOff);
        _this call FUNC(showFlight);
    }] call CBA_fnc_addEventHandler;
};
