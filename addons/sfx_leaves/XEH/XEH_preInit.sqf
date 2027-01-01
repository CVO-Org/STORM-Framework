#include "..\script_component.hpp"


// The trees: the server picks them and sends the list, every client shows those near its camera. Before the settings, which can start it
[PLACES, createHashMapFromArray [
    ["isNeeded",       { !isNil QGVAR(slots) || { !isNil QGVAR(fixed) } || { GETMGVAR(set_background,"") isNotEqualTo "" } }],
    ["getRequest",     { _this call FUNC(getRequest) }],
    ["findPlaces",     { _this call FUNC(findTrees) }],
    ["isValid",        {
        params ["_tree"];
        !isNull _tree && { damage _tree < 1 } && { !((str getPosWorld _tree) in GETMGVAR(blocked,createHashMap)) }
    }],
    ["getList",        { _this call FUNC(getList) }],
    ["onStop",         { GVAR(kinds) = nil; GVAR(blocked) = nil }],
    ["serverInterval", SERVER_TICK],

    ["getState",       {
        params ["_entry"];
        _entry params ["_tree", "_name", "_intensity", "_kind"];
        private _strength = GETMGVAR(set_strength,1);
        if ( _strength <= 0 || { isNull _tree } || { damage _tree >= 1 } ) exitWith { [] };
        [_name, _intensity, _strength, _kind]
    }],
    ["show",           {
        params ["_entry"];
        _entry params ["_tree", "_name", "_intensity", "_kind"];
        [_tree, _name, _intensity * GETMGVAR(set_strength,1), _kind] call FUNC(createSources)
    }],
    ["hide",           { params ["_sources"]; { deleteVehicle (_x select 0) } forEach _sources }],
    ["afterTick",      { _this call FUNC(limitDrops) }],
    ["clientInterval", CLIENT_TICK],
    ["viewDistance",   VIEW_DISTANCE]
]] call EFUNC(core_placement,register);


#include "initSettings.inc.sqf"


// trees of the modules and scripts, from any machine
if ( isServer ) then {
    [QGVAR(addTree),    { _this call FUNC(addTree) }]    call CBA_fnc_addEventHandler;
    [QGVAR(removeTree), { _this call FUNC(removeTree) }] call CBA_fnc_addEventHandler;
    [QGVAR(toggleTree), { _this call FUNC(toggleTree) }] call CBA_fnc_addEventHandler;
};
