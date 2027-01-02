#include "..\script_component.hpp"

// Server: the loop of the flocks. While the birds are off and no flock is left, a run ends at its first lines
if ( isServer ) then {
    [{ [] call FUNC(serverTick) }, SERVER_TICK] call CBA_fnc_addPerFrameHandler;
};
