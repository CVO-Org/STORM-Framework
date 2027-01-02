#include "..\script_component.hpp"


// The fires: the server picks the places and sends the list, every client shows those near its camera
[PLACES, createHashMapFromArray [
    ["isNeeded",       { !isNil QGVAR(slots) }],
    ["getRequest",     { _this call FUNC(getRequest) }],
    ["findPlaces",     { _this call FUNC(findPlaces) }],
    ["serverInterval", SERVER_TICK],

    ["show",           { params ["_entry"]; _entry call FUNC(createFire) }],
    // the flames go out at once, the smoke in the air and the light fade
    ["hide",           { params ["_sources"]; deleteVehicle _sources }],
    ["afterTick",      { _this call FUNC(updateLights) }],
    ["clientInterval", CLIENT_TICK],
    ["viewDistance",   VIEW_DISTANCE]
]] call EFUNC(core_placement,register);
