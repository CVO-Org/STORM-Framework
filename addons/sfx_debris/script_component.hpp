#define COMPONENT sfx_debris


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED SFX Debris


#include "\zrn\storm\addons\main\script_mod.hpp"
#include "\zrn\storm\addons\main\script_macros.hpp"

// What an object does right now, see storm_sfx_debris_fnc_animateObject
#define PHASE_FLIGHT 0
#define PHASE_FALL 1
#define PHASE_REST 2
#define PHASE_DONE 3
