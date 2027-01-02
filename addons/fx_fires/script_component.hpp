#define COMPONENT fx_fires


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED Effects: Fires


#include "\zrn\storm\addons\main\script_mod.hpp"
#include "\zrn\storm\addons\main\script_macros.hpp"


// Type of the fires in core_placement
#define PLACES "fires"

// Kinds of fires: flat in the grass, a large one with high flames, in the crown of a tree, and in a bush
#define FIRE_LOW 0
#define FIRE_HIGH 1
#define FIRE_TREE 2
#define FIRE_BUSH 3

// A fire in a plant takes one of the trees and bushes within this many metres of a random place. From this height on it burns like a tree
#define PLANT_RADIUS 40
#define TREE_HEIGHT 4

// Seconds between two runs of the server, which lights and puts out the fires. A group gets one new fire in each of them
#define SERVER_TICK 2
// Players share their fires within this part of the radius in which fires start. With the whole radius, two players with a few hundred
// metres between them would get only half as many
#define GROUP_SHARE 0.5
// A fire that burns may be this many times further away than a new one, so it doesn't go out when a player takes a few steps
#define MARGIN 1.5
// Seconds between two changes of the light on a client
#define CLIENT_TICK 0.1
// Metres from the camera within which a client shows a fire
#define VIEW_DISTANCE 800
// Seconds in which the light of a fire comes and goes
#define FADE_TIME 6
// Fires with a light at the same time. The game shows only a few lights at once and drops others at random, so these are few and strong:
// the closest ones, and a large fire counts as this many times closer. One that is lit already counts as closer too, so they don't swap
// all the time
#define LIGHT_LIMIT 4
#define LIGHT_LARGE 3
#define LIGHT_KEEP 1.3
// Fires within this many metres of each other share one light. Every further fire makes it brighter by this part, up to the largest factor
#define LIGHT_GROUP 40
#define LIGHT_GROUP_GAIN 0.3
#define LIGHT_GROUP_MAX 2
