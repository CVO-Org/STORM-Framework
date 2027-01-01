#define COMPONENT sfx_blowing


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED SFX Blowing


#include "\zrn\storm\addons\main\script_mod.hpp"
#include "\zrn\storm\addons\main\script_macros.hpp"


// Type of the spots in core_placement
#define STREAMERS "streamers"

// Seconds between two runs of the server, which finds new spots and drops old ones
#define SERVER_TICK 2
// Spots that a group gets in one run at most: enough for a player who runs, and the first ones of a storm don't all cost time in one frame
#define STEP_MAX 6
// Players share their spots within this part of the radius. Further apart, the one at the edge would see too few
#define GROUP_SHARE 0.5
// A spot stays while it is at most this many times further away than a new one, so it doesn't go when a player takes a few steps
#define MARGIN 1.5
// Degrees that the wind may turn before a spot is dropped. The gusts of a storm turn it by less than half of it
#define TURN_MAX 15
// Metres around a player in which there are always spots, also in the densest fog. The same as for the particles
#define FOG_RADIUS_MIN 15
// Metres above the ground up to which a player gets spots
#define ALTITUDE_MAX 100

// Seconds between two runs of a client: a burst starts and ends with it, and the next streaks get another direction and model. Less than
// the time between two streaks of one spot
#define CLIENT_TICK 0.2
// Metres from the camera within which a client shows the bursts of a spot. The spots of a player start up to 2 s upwind of the radius
#define VIEW_DISTANCE 100
