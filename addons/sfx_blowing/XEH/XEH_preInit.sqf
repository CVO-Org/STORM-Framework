#include "..\script_component.hpp"


// Both effects: the server finds the spots and sends the list, every client runs the bursts of those near its camera
private _common = createHashMapFromArray [
    ["findPlaces",     { _this call FUNC(findPlaces) }],
    // the ground and the walls were checked for another direction of the wind
    ["isValid",        {
        params ["", "_data"];
        private _turn = abs (windDir - (_data select 1));
        (_turn min (360 - _turn)) <= TURN_MAX
    }],
    ["getList",        { params ["_active"]; _active apply { _x select 1 select 0 } }],
    ["serverInterval", SERVER_TICK],

    // shown only while a burst blows
    ["getState",       {
        params ["_spot"];
        private _burst = [_spot] call FUNC(getBurst);
        [[_burst], []] select (_burst < 0)
    }],
    ["hide",           { params ["_data"]; deleteVehicle (_data select 0) }],
    ["clientInterval", CLIENT_TICK],
    ["viewDistance",   VIEW_DISTANCE]
];

private _streamers = createHashMapFromArray [
    ["isNeeded",       { GETMGVAR(set_background,"") isNotEqualTo "" || { [EFFECT_STREAMERS] call FUNC(getSlots) isNotEqualTo [] } }],
    ["getRequest",     { params ["_targets"]; [_targets, EFFECT_STREAMERS] call FUNC(getRequest) }],
    ["show",           { params ["_spot"]; [_spot] call FUNC(startBurst) }],
    // another speed, tilt and model all the time, so no two streaks in a row look the same
    ["afterTick",      {
        params ["_shown"];
        {
            private _data = _y select 1;
            _data set [2, _data call FUNC(alignSource)];
        } forEach _shown;
        false
    }]
];
_streamers merge _common;
[STREAMERS, _streamers] call EFUNC(core_placement,register);

private _plumes = createHashMapFromArray [
    ["isNeeded",       { [EFFECT_PLUMES] call FUNC(getSlots) isNotEqualTo [] }],
    ["getRequest",     { params ["_targets"]; [_targets, EFFECT_PLUMES] call FUNC(getRequest) }],
    ["show",           { params ["_spot"]; [_spot] call FUNC(startPlume) }],
    ["afterTick",      { params ["_shown"]; [values _shown apply { _x select 1 }] call FUNC(thinPlumes); false }]
];
_plumes merge _common;
[PLUMES, _plumes] call EFUNC(core_placement,register);


// after the types, a setting can start the loop
#include "initSettings.inc.sqf"
