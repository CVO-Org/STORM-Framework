#define COMPONENT fx_interference


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED Effects: Interference


#include "\zrn\storm\addons\main\script_mod.hpp"
#include "\zrn\storm\addons\main\script_macros.hpp"

// seconds between two failures, at least
#define MIN_PAUSE 3
// seconds a failure takes, at least and at most
#define MIN_DURATION 0.2
#define MAX_DURATION 5
