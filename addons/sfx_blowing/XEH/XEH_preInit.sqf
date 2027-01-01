#include "..\script_component.hpp"


// The streamers: the server finds the spots and sends the list, every client runs the bursts of those near its camera
[STREAMERS, createHashMapFromArray [
    ["isNeeded",       { !isNil QGVAR(slots) }],
    ["getRequest",     { _this call FUNC(getRequest) }],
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
    ["show",           { params ["_spot"]; [_spot] call FUNC(startBurst) }],
    ["hide",           { params ["_data"]; deleteVehicle (_data select 0) }],
    // another direction, tilt and model all the time, so no two streaks in a row look the same
    ["afterTick",      {
        params ["_shown"];
        {
            private _data = _y select 1;
            _data set [2, _data call FUNC(alignSource)];
        } forEach _shown;
        false
    }],
    ["clientInterval", CLIENT_TICK],
    ["viewDistance",   VIEW_DISTANCE]
]] call EFUNC(core_placement,register);
