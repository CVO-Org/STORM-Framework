#define COMPONENT fx_avifauna


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED Effects: Birds


#include "\zrn\storm\addons\main\script_mod.hpp"
#include "\zrn\storm\addons\main\script_macros.hpp"


// A sound of this addon for playSound3D, which takes the file of an addon without a leading backslash
#define SOUND(name) QUOTE(MAINPREFIX\PREFIX\addons\COMPONENT\data\name.ogg)

// Seconds between two runs of the server
#define SERVER_TICK 2

// The calls: the time is cut into slots of this many seconds. Every machine works out from the seed of a flock and the number
// of the slot whether the flock calls in it, and which call. So all players hear the same, and nothing is sent
#define SLOT 4
// Slots before the numbers repeat (about 18 hours), and seeds a flock can have. Seed * SLOT_COUNT + slot has to stay below 2^24,
// up to where a number of the game is exact
#define SLOT_COUNT 16384
#define SEED_COUNT 1000

// What a machine draws from the seed of a flock in a slot
#define DRAW_CALL 0
#define DRAW_DELAY 1
#define DRAW_SOUND 2
#define DRAW_FILE 3
#define DRAW_VOICE 4
#define DRAWS 5

// The value of a flock in the namespace that all machines have
#define FLOCK_PARAMS ["_revision", "_kind", "_count", "_seed", "_mood", "_position", "_flight"]
// Name of that value for a flock
#define FLOCK_NAME(id) (format ["flock_%1", id])
#define FLOCK_PREFIX "flock_"

// Seconds in which a shooter is reported once, so a burst is one noise
#define SHOT_GAP 0.3
// Seconds within which the players who feel an earthquake tell the server about the same one
#define QUAKE_TIME 15
// Seconds between two messages of a machine about where its units made noise
#define HEARD_TICK 10

// Seconds between two looks of a client for flocks that fly and whose birds it doesn't show yet
#define SHOW_TICK 1

// Seconds of the flight of a flock that circles: it never ends by itself, the server sends the next flight
#define CIRCLE_TIME 1e6

// Modes of the setting "Birds"
#define MODE_OFF 0
#define MODE_TERRAIN 1
#define MODE_EVERYWHERE 2

// Metres around a place in which the nearest flock is scared, see storm_fx_avifauna_fnc_scare
#define SCARE_RADIUS 100
// A Zeus deleted the helper of a flock: for this many seconds the server puts no flock of its own within this many metres of
// where the birds sat, which is that plant
#define HELPER_BLOCK 600
#define HELPER_RADIUS 2
// Two homes that are positions are the same place within this many metres: a Zeus who places a module onto another one
// means the same flock
#define PLACE_RADIUS 3
