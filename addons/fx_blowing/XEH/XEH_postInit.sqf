#include "..\script_component.hpp"

// Server: the background setting may already be on at mission start
if ( isServer ) then {
    [STREAMERS] call EFUNC(core_placement,startLoop);
};
