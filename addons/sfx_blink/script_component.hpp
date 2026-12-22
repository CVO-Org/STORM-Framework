#define COMPONENT sfx_blink


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED SFX Blink


#include "\zrn\storm\addons\main\script_mod.hpp"
#include "\zrn\storm\addons\main\script_macros.hpp"


// Limits that no preset and no setting can change, so that blinks never flicker.
// Seconds between two blinks, at least
#define MIN_PAUSE 3
// Seconds a blink takes, at most. The duration in RscTitles.hpp has to be longer
#define MAX_DURATION 1
