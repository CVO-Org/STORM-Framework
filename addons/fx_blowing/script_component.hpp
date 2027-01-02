#define COMPONENT fx_blowing


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED Effects: Blowing


#include "\zrn\storm\addons\main\script_mod.hpp"
#include "\zrn\storm\addons\main\script_macros.hpp"


// Types of the spots in core_placement
#define STREAMERS "streamers"
#define PLUMES "plumes"
// The effects in CfgStorm_Effects they belong to
#define EFFECT_STREAMERS "blowing"
#define EFFECT_PLUMES "plumes"

// Seconds between two runs of the server, which finds new spots and drops old ones
#define SERVER_TICK 2
// Spots that a group gets in one run at most: enough for a player who runs, and the first ones of a storm don't all cost time in one frame
#define STEP_MAX 6
// Players share their spots within this part of the radius. Further apart, the one at the edge would see too few
#define GROUP_SHARE 0.5
// Seconds that the spots are ahead of a player who moves. Without it nearly all of them stay behind and still count
#define LEAD_TIME 2.5
// The same for the plumes: 2.3 s until a cloud arrives, and the rest because the spots drift back while it moves. See "Plumes" in DESIGN.md
#define LEAD_TIME_PLUMES 5
// Degrees that the wind may turn before a spot is dropped. The gusts of a storm turn it by less than half of it
#define TURN_MAX 15
// Seconds that the way downwind of a spot has to be free. Streaks with a shorter life are only a flicker
#define MIN_TIME 1.5
// Metres around a player in which there are always spots, also in the densest fog. The same as for the particles
#define FOG_RADIUS_MIN 15
// Metres above the ground up to which a player gets spots
#define ALTITUDE_MAX 100

// Seconds between two runs of a client: a burst starts and ends with it, and the next streaks get another speed and model. Less than
// the time between two streaks of one spot
#define CLIENT_TICK 0.2
// Metres from the camera within which a client shows the bursts of a spot. The spots of a player start up to 2 s upwind of the radius
#define VIEW_DISTANCE 100
// Particles per second that all plumes on a client drop together at most, about 7,000 live ones. A group has 540 to 600. With more of
// them near the camera, every plume gets thinner by the same factor, so the smoke of the players isn't pushed out of the limit of the game
#define PLUMES_RATE_MAX 1500
