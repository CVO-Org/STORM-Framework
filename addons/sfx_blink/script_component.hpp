#define COMPONENT sfx_blink


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED SFX Blink


#include "\zrn\storm\addons\main\script_mod.hpp"
#include "\zrn\storm\addons\main\script_macros.hpp"


// Limits that no preset and no setting can change, so that blinks never flicker.
// Seconds between two series of blinks, at least, in real time
#define MIN_PAUSE 3
// Seconds a blink takes, at most. The duration of the layer in RscTitles.hpp has to be longer
#define MAX_DURATION 1

// Seconds between two runs of the timer
#define TICK 0.5

// The eye irritation, 0..100 (see DESIGN.md)
#define IRRITATION_MAX 100
// a series of blinks starts at UPPER and ends below LOWER
#define SERIES_UPPER 70
#define SERIES_LOWER 40
// points per second the eyes recover without wind, in cover or with eye protection
#define DECAY 1
// points per second once nothing irritates the eyes any more (no storm, no wind): after a storm they are clear within seconds
#define DECAY_CALM 10
// during a series the eyes get irritated half as fast, so that a dense storm doesn't keep the player blinking forever
#define SERIES_RATE 0.5
// points one blink takes away, random in between. A blink on the key takes away more
#define RELIEF_MIN 5
#define RELIEF_MAX 20
#define KEY_RELIEF_MIN 10
#define KEY_RELIEF_MAX 25
// seconds between two blinks on the key, at least, in real time
#define KEY_COOLDOWN 1

// One blink: seconds, random in between
#define BLINK_DURATION_MIN 0.15
#define BLINK_DURATION_MAX 0.5
// chance that a blink only flutters: the lids close to FLUTTER_MIN..FLUTTER_MAX
#define FLUTTER_CHANCE 0.2
#define FLUTTER_MIN 0.4
#define FLUTTER_MAX 0.7
// Seconds between two blinks of a series, random in between
#define GAP_MIN 0.3
#define GAP_MAX 1.2
// a double blink: the next one follows after DOUBLE_GAP_MIN..MAX, the lids only open to DOUBLE_OPEN_MIN..MAX closed in between.
// Never two double blinks in a row: at most two fast blinks
#define DOUBLE_CHANCE 0.25
#define DOUBLE_GAP_MIN 0.1
#define DOUBLE_GAP_MAX 0.2
#define DOUBLE_OPEN_MIN 0.25
#define DOUBLE_OPEN_MAX 0.5

// Squinting: the lids start to close at SQUINT_START and are at SQUINT_MAX at 100. 1 would be closed
#define SQUINT_START 20
#define SQUINT_MAX 0.33
// how dark the lids are while squinting
#define SQUINT_ALPHA 0.9

// goggle dust: points for one more stage of dust on the lens
#define DUST_STAGE 100
