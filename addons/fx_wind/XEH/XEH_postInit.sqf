#include "..\script_component.hpp"

// seconds between two looks at the wind. A gust of the storm rises within a few seconds
#define TICK 0.5

if ( hasInterface ) then { [FUNC(soundTick), TICK] call CBA_fnc_addPerFrameHandler };
