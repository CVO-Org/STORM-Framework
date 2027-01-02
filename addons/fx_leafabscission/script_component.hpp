#define COMPONENT fx_leafabscission


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED Effects: Leaf fall


#include "\zrn\storm\addons\main\script_mod.hpp"
#include "\zrn\storm\addons\main\script_macros.hpp"


// Type of the trees in core_placement
#define PLACES "leafabscission"
// Seconds between two runs of the tree selection on the server
#define SERVER_TICK 2
// Seconds between two runs of the particle sources on a client
#define CLIENT_TICK 1
// Metres from the camera within which a client shows the leaves of a tree
#define VIEW_DISTANCE 400
// A lone player gets this share of maxTrees, a group of 4 or more all of them
#define LONE_SHARE 0.5
// In fog, only trees that can be seen drop leaves, but never less than this many metres around a player
#define FOG_RADIUS_MIN 15
// And those upwind behind them: they can't be seen, but the wind carries their leaves past the player. The centre of that place in parts
// of the radius, its size, and the wind from which on there is one (m/s)
#define UPWIND_SHIFT 1.5
#define UPWIND_SIZE 0.75
#define UPWIND_WIND 3
// a tree that drops leaves already may be this many times further away, so it doesn't come and go with the fog and the wind
#define FOG_MARGIN 1.3

// Steps in which the server sends the intensity of a tree. Finer changes aren't sent, so the network stays quiet
#define INTENSITY_STEP 0.1
// Leaves a client drops per second, all trees together. With lifetimes of 10 to 20 seconds that is
// about 300 to 400 live particles, see the particle limit in DESIGN.md
#define MAX_DROPS 20
