/*
* Author: Zorn
* Registers a type of places for the placement scenario, on every machine and in preInit, like an effect does.
* Its places are random positions. Showing one only counts.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call mptest_fnc_placementType;
*
* Public: No
*/

// server: places for the group, 0 ends the loop. Client: how many places were ever shown
mptest_placementCount = 0;
mptest_placementShows = 0;

["mptest_places", createHashMapFromArray [
    ["isNeeded",       { mptest_placementCount > 0 }],
    ["getRequest",     {
        if ( mptest_placementCount isEqualTo 0 ) exitWith { createHashMap };
        createHashMapFromArray [["count", mptest_placementCount], ["radius", 200], ["distanceMin", 5], ["lifeMin", 3600], ["lifeMax", 3600]]
    }],
    ["findPlaces",     {
        params ["_position", "_radius", "_count"];
        private _places = [];
        for "_i" from 1 to _count do { _places pushBack [AGLToASL (_position getPos [random _radius, random 360]), _i] };
        _places
    }],
    ["serverInterval", 2],
    ["show",           { params ["_entry"]; mptest_placementShows = mptest_placementShows + 1; _entry select 1 }],
    ["hide",           {}],
    ["clientInterval", 1],
    // every place, wherever the player stands
    ["viewDistance",   100000]
]] call storm_core_placement_fnc_register;
