#define COMPONENT fx_debris


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED Effects: Debris


#include "\zrn\storm\addons\main\script_mod.hpp"
#include "\zrn\storm\addons\main\script_macros.hpp"

// Metres. Smaller objects like hailstones are only shown close by, and sound quiet and bright
#define SMALL_SIZE 0.2

// Seconds in which the start and the impact throw out their particles
#define BURST_TIME 0.2

// Seconds until the flash of an impact has faded
#define FLASH_TIME 0.6

// Metres in which everything of a break-up can be seen, also the small parts: it happens far away in the sky
#define VISIBLE_DISTANCE_SKY 6000

// What an object does right now, see storm_fx_debris_fnc_animateObject
#define PHASE_FLIGHT 0
#define PHASE_FALL 1
#define PHASE_REST 2
#define PHASE_DONE 3
